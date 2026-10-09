<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreExpenseRequest;
use App\Http\Requests\UpdateExpenseRequest;
use App\Models\Expense;
use App\Models\Income;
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
        $categories = $this->allCategoriesForUser();

        return Inertia::render('Expenses/Index', [
            'expenses' => $expenses->map(fn (Expense $expense) => $this->expenseData($expense))->values(),
            'todayTotal' => round($expenses->sum(fn (Expense $expense) => (float) $expense->amount), 2),
            'today' => today()->toDateString(),
            'categories' => $categories,
        ]);
    }

    public function log(Request $request): Response
    {
        $expenses = Expense::query()
            ->when($request->filled('start'), fn ($builder) => $builder->whereDate('spent_on', '>=', $request->string('start')->toString()))
            ->when($request->filled('end'), fn ($builder) => $builder->whereDate('spent_on', '<=', $request->string('end')->toString()))
            ->when($request->filled('category'), fn ($builder) => $builder->where('category', $request->string('category')->toString()))
            ->latest('spent_on')
            ->latest('created_at')
            ->get();

        $incomes = Income::query()
            ->when($request->filled('start'), fn ($builder) => $builder->whereDate('received_on', '>=', $request->string('start')->toString()))
            ->when($request->filled('end'), fn ($builder) => $builder->whereDate('received_on', '<=', $request->string('end')->toString()))
            ->latest('received_on')
            ->latest('created_at')
            ->get();

        $entries = collect([])
            ->concat($expenses->map(fn (Expense $expense) => $this->expenseData($expense)))
            ->concat($incomes->map(fn (Income $income) => $this->incomeData($income)))
            ->sortByDesc(fn (array $entry) => $entry['date'])
            ->values();

        if ($request->filled('search')) {
            $search = mb_strtolower($request->string('search')->toString());
            $entries = $entries->filter(fn (array $entry) => str_contains(mb_strtolower($entry['label']), $search));
        }

        if ($request->filled('category')) {
            $category = $request->string('category')->toString();
            if ($category === 'income') {
                $entries = $entries->filter(fn (array $entry) => $entry['type'] === 'income');
            } else {
                $entries = $entries->filter(fn (array $entry) => $entry['type'] === 'expense' && $entry['category'] === $category);
            }
        }

        $page = $request->integer('page', 1);
        $perPage = 12;
        $paginated = new LengthAwarePaginator(
            $entries->forPage($page, $perPage),
            $entries->count(),
            $perPage,
            $page,
            ['path' => $request->url(), 'query' => $request->query()],
        );

        $todayExpenses = Expense::query()->whereDate('spent_on', today())->get();

        return Inertia::render('Log/Index', [
            'entries' => $paginated->through(fn (array $entry) => $entry)->toArray(),
            'filters' => [
                'start' => $request->string('start')->toString(),
                'end' => $request->string('end')->toString(),
                'category' => $request->string('category')->toString(),
                'search' => $request->string('search')->toString(),
            ],
            'categories' => array_merge(Expense::CATEGORY_OPTIONS, ['income']),
            'currentBalance' => round($this->currentBalanceForUser(), 2),
            'todayTotal' => round($todayExpenses->sum(fn (Expense $expense) => (float) $expense->amount), 2),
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
            'subtract_from_income' => (bool) ($data['subtract_from_income'] ?? true),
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
            'subtract_from_income' => array_key_exists('subtract_from_income', $data)
                ? (bool) $data['subtract_from_income']
                : (bool) $expense->subtract_from_income,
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
            'type' => 'expense',
            'label' => $expense->item_name,
            'item_name' => $expense->item_name,
            'amount' => (float) $expense->amount,
            'category' => $expense->category,
            'note' => $expense->note,
            'subtract_from_income' => (bool) $expense->subtract_from_income,
            'spent_on' => $expense->spent_on->toDateString(),
            'date' => $expense->spent_on->toDateString(),
        ];
    }

    private function incomeData(Income $income): array
    {
        return [
            'id' => $income->id,
            'type' => 'income',
            'label' => $income->source,
            'source' => $income->source,
            'amount' => (float) $income->amount,
            'category' => null,
            'note' => $income->note,
            'spent_on' => $income->received_on->toDateString(),
            'date' => $income->received_on->toDateString(),
        ];
    }

    private function currentBalanceForUser(): float
    {
        try {
            $incomeTotal = Income::query()->get()->sum(fn (Income $income) => (float) $income->amount);
            $expenseTotal = Expense::query()->where('subtract_from_income', true)->get()->sum(fn (Expense $expense) => (float) $expense->amount);

            return round($incomeTotal - $expenseTotal, 2);
        } catch (\Throwable $exception) {
            return 0.0;
        }
    }

    private function allCategoriesForUser(): array
    {
        $custom = \App\Models\Category::all()->map(fn (\App\Models\Category $cat) => [
            'slug' => $cat->slug,
            'name' => $cat->name,
            'icon' => $cat->icon,
            'is_default' => false,
        ])->toArray();

        return array_merge(SettingsController::DEFAULT_CATEGORIES, $custom);
    }
}
