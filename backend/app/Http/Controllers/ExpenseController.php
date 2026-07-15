<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreExpenseRequest;
use App\Http\Requests\UpdateExpenseRequest;
use App\Models\Expense;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Pagination\LengthAwarePaginator;
use Inertia\Inertia;
use Inertia\Response;

class ExpenseController extends Controller
{
    public function index(): Response
    {
        $expenses = Expense::query()->whereDate('spent_on', today())->latest()->get();

        return Inertia::render('Expenses/Index', [
            'expenses' => $expenses->map(fn (Expense $expense) => $this->expenseData($expense))->values(),
            'todayTotal' => round($expenses->sum(fn (Expense $expense) => (float) $expense->amount), 2),
            'today' => today()->toDateString(),
            'categories' => Expense::CATEGORY_OPTIONS,
        ]);
    }

    public function log(Request $request): Response
    {
        $query = Expense::query()
            ->when($request->filled('start'), fn ($builder) => $builder->whereDate('spent_on', '>=', $request->string('start')->toString()))
            ->when($request->filled('end'), fn ($builder) => $builder->whereDate('spent_on', '<=', $request->string('end')->toString()))
            ->when($request->filled('category'), fn ($builder) => $builder->where('category', $request->string('category')->toString()))
            ->latest('spent_on')
            ->latest('created_at');

        $expenses = $query->get()
            ->when($request->filled('search'), fn ($collection) => $collection->filter(fn (Expense $expense) => str_contains(mb_strtolower($expense->item_name), mb_strtolower($request->string('search')->toString()))))
            ->values();

        $page = $request->integer('page', 1);
        $perPage = 12;
        $paginated = new LengthAwarePaginator(
            $expenses->forPage($page, $perPage),
            $expenses->count(),
            $perPage,
            $page,
            ['path' => $request->url(), 'query' => $request->query()],
        );

        return Inertia::render('Log/Index', [
            'expenses' => $paginated->through(fn (Expense $expense) => $this->expenseData($expense))->toArray(),
            'filters' => [
                'start' => $request->string('start')->toString(),
                'end' => $request->string('end')->toString(),
                'category' => $request->string('category')->toString(),
                'search' => $request->string('search')->toString(),
            ],
            'categories' => Expense::CATEGORY_OPTIONS,
        ]);
    }

    public function store(StoreExpenseRequest $request): RedirectResponse
    {
        $data = $request->validated();
        $amount = round((float) $data['amount'], 2);

        Expense::create([
            'item_name' => $data['item_name'],
            'amount' => $amount,
            'category' => $data['category'],
            'note' => $data['note'] ?? null,
            'spent_on' => $data['spent_on'] ?? today()->toDateString(),
        ]);

        return to_route('expenses.index')->with('success', 'Expense added.');
    }

    public function update(UpdateExpenseRequest $request, Expense $expense): RedirectResponse
    {
        $this->authorize('update', $expense);

        $data = $request->validated();
        $amount = round((float) $data['amount'], 2);

        $expense->update([
            'item_name' => $data['item_name'],
            'amount' => $amount,
            'category' => $data['category'],
            'note' => $data['note'] ?? null,
        ]);

        return to_route('expenses.index')->with('success', 'Expense updated.');
    }

    public function destroy(Expense $expense): RedirectResponse
    {
        $this->authorize('delete', $expense);
        $expense->delete();

        return to_route('expenses.index')->with('success', 'Expense deleted.');
    }

    private function expenseData(Expense $expense): array
    {
        return [
            'id' => $expense->id,
            'item_name' => $expense->item_name,
            'amount' => (float) $expense->amount,
            'category' => $expense->category,
            'note' => $expense->note,
            'spent_on' => $expense->spent_on->toDateString(),
        ];
    }
}
