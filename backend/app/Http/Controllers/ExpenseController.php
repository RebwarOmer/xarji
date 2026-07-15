<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreExpenseRequest;
use App\Http\Requests\UpdateExpenseRequest;
use App\Models\Expense;
use Illuminate\Http\RedirectResponse;
use Inertia\Inertia;
use Inertia\Response;

class ExpenseController extends Controller
{
    public function index(): Response
    {
        $expenses = Expense::query()->whereDate('spent_on', today())->latest()->get();

        return Inertia::render('Expenses/Index', [
            'expenses' => $expenses->map(fn (Expense $expense) => $this->expenseData($expense))->values(),
            'todayTotal' => round($expenses->sum(fn (Expense $expense) => (float) $expense->total_price), 2),
            'today' => today()->toDateString(),
        ]);
    }

    public function store(StoreExpenseRequest $request): RedirectResponse
    {
        $data = $request->validated();
        $quantity = (float) $data['quantity'];
        $total = round((float) $data['total_price'], 2);

        Expense::create([
            'item_name' => $data['item_name'],
            'quantity' => $quantity,
            'unit_price' => round($total / $quantity, 2),
            'total_price' => $total,
            'spent_on' => $data['spent_on'] ?? today()->toDateString(),
        ]);

        return to_route('expenses.index')->with('success', 'Expense added.');
    }

    public function update(UpdateExpenseRequest $request, Expense $expense): RedirectResponse
    {
        $this->authorize('update', $expense);

        $data = $request->validated();
        $quantity = (float) $data['quantity'];
        $total = round((float) $data['total_price'], 2);

        $expense->update([
            'item_name' => $data['item_name'],
            'quantity' => $quantity,
            'unit_price' => round($total / $quantity, 2),
            'total_price' => $total,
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
            'quantity' => (float) $expense->quantity,
            'total_price' => (float) $expense->total_price,
            'spent_on' => $expense->spent_on->toDateString(),
        ];
    }
}
