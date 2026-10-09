<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreIncomeRequest;
use App\Http\Requests\UpdateIncomeRequest;
use App\Models\Expense;
use App\Models\Income;
use App\Models\IncomeLock;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Inertia\Inertia;
use Inertia\Response;

class IncomeController extends Controller
{
    public function index(Request $request): Response
    {
        $incomes = Income::query()->latest('received_on')->latest('created_at')->get();
        $lockEnabled = IncomeLock::where('user_id', auth()->id())->exists();
        $locked = false;

        if ($lockEnabled) {
            $sessionVal = $request->session()->get("income_unlocked_for_user_" . auth()->id(), false);
            $sessionUnlocked = false;
            if ($sessionVal === true) {
                $sessionUnlocked = true;
            } elseif (is_numeric($sessionVal)) {
                $sessionUnlocked = ((int) $sessionVal) > time();
            }

            $oneTimeUnlocked = $request->query('unlocked') === '1' || $request->query('unlocked') === 'true';

            $locked = ! ($sessionUnlocked || $oneTimeUnlocked);
        }

        $grossIncome = (float) $incomes->sum(fn (Income $income) => (float) $income->amount);
        $deductedExpenses = (float) Expense::query()
            ->where('user_id', $request->user()->id)
            ->where('subtract_from_income', true)
            ->get()
            ->sum(fn (Expense $expense) => (float) $expense->amount);
        $netIncome = round($grossIncome - $deductedExpenses, 2);

        return Inertia::render('Income/Index', [
            'incomes' => $incomes,
            'totalIncome' => $netIncome,
            'grossIncome' => round($grossIncome, 2),
            'deductedExpenses' => round($deductedExpenses, 2),
            'todayTotal' => round($incomes->filter(fn (Income $income) => $income->received_on?->toDateString() === today()->toDateString())->sum(fn (Income $income) => (float) $income->amount), 2),
            'today' => today()->toDateString(),
            'lockEnabled' => $lockEnabled,
            'locked' => $locked,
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
            'received_on' => $data['received_on'] ?? $income->received_on,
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
