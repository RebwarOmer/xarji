<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreIncomeRequest;
use App\Http\Requests\UpdateIncomeRequest;
use App\Models\Income;
use Illuminate\Http\RedirectResponse;
use Inertia\Inertia;
use Inertia\Response;

class IncomeController extends Controller
{
    public function index(): Response
    {
        $incomes = Income::query()->latest('received_on')->latest('created_at')->get();

        return Inertia::render('Income/Index', [
            'incomes' => $incomes,
            'totalIncome' => round($incomes->sum(fn (Income $income) => (float) $income->amount), 2),
            'todayTotal' => round($incomes->where('received_on', today()->toDateString())->sum(fn (Income $income) => (float) $income->amount), 2),
            'today' => today()->toDateString(),
        ]);
    }

    public function store(StoreIncomeRequest $request): RedirectResponse
    {
        $data = $request->validated();
        $amount = round((float) $data['amount'], 2);

        Income::create([
            'source' => $data['source'],
            'amount' => $amount,
            'note' => $data['note'] ?? null,
            'received_on' => $data['received_on'] ?? today()->toDateString(),
        ]);

        return to_route('income.index')->with('success', 'Income added.');
    }

    public function update(UpdateIncomeRequest $request, Income $income): RedirectResponse
    {
        $this->authorize('update', $income);

        $data = $request->validated();
        $amount = round((float) $data['amount'], 2);

        $income->update([
            'source' => $data['source'],
            'amount' => $amount,
            'note' => $data['note'] ?? null,
        ]);

        return to_route('income.index')->with('success', 'Income updated.');
    }

    public function destroy(Income $income): RedirectResponse
    {
        $this->authorize('delete', $income);
        $income->delete();

        return to_route('income.index')->with('success', 'Income deleted.');
    }
}
