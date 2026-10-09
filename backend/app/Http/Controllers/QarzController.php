<?php

namespace App\Http\Controllers;

use App\Models\Expense;
use App\Models\IncomeLock;
use App\Models\Qarz;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Crypt;
use Illuminate\Support\Facades\DB;
use Inertia\Inertia;
use Inertia\Response;

class QarzController extends Controller
{
    public function index(Request $request): Response
    {
        $lockEnabled = IncomeLock::where('user_id', auth()->id())->exists();
        $locked = $this->isLocked($request);

        $qarzs = $locked ? collect([]) : Qarz::query()
            ->orderBy('due_date', 'asc')
            ->get()
            ->map(fn (Qarz $item) => [
                'id' => $item->id,
                'type' => $item->type,
                'title' => $item->title,
                'total_amount' => (float) $item->total_amount,
                'remaining_balance' => (float) $item->remaining_balance,
                'monthly_payment' => $item->monthly_payment !== null ? (float) $item->monthly_payment : null,
                'due_date' => $item->due_date?->format('Y-m-d'),
                'created_at' => $item->created_at?->toIso8601String(),
            ]);

        return Inertia::render('Qarz/Index', [
            'qarzs' => $qarzs,
            'lockEnabled' => $lockEnabled,
            'locked' => $locked,
        ]);
    }

    public function store(Request $request): RedirectResponse
    {
        if ($this->isLocked($request)) {
            return redirect()->route('qarz.index')->with('error', 'Debt records are locked. Please unlock first.');
        }

        $validated = $request->validate([
            'type' => ['required', 'in:qarz,qist'],
            'title' => ['required', 'string', 'max:255'],
            'total_amount' => ['required', 'numeric', 'min:0.01'],
            'monthly_payment' => ['required_if:type,qist', 'nullable', 'numeric', 'min:0.01'],
            'due_date' => ['required', 'date'],
        ]);

        Qarz::create([
            'type' => $validated['type'],
            'title' => $validated['title'],
            'total_amount' => $validated['total_amount'],
            'remaining_balance' => $validated['total_amount'],
            'monthly_payment' => $validated['type'] === 'qist' ? $validated['monthly_payment'] : null,
            'due_date' => $validated['due_date'],
        ]);

        return redirect()->back()->with('success', 'Debt item added successfully.');
    }

    public function update(Request $request, Qarz $qarz): RedirectResponse
    {
        if ($this->isLocked($request)) {
            return redirect()->route('qarz.index')->with('error', 'Debt records are locked. Please unlock first.');
        }

        $validated = $request->validate([
            'type' => ['required', 'in:qarz,qist'],
            'title' => ['required', 'string', 'max:255'],
            'total_amount' => ['required', 'numeric', 'min:0.01'],
            'monthly_payment' => ['required_if:type,qist', 'nullable', 'numeric', 'min:0.01'],
            'due_date' => ['required', 'date'],
        ]);

        $oldTotal = (float) $qarz->total_amount;
        $oldRemaining = (float) $qarz->remaining_balance;
        $newTotal = (float) $validated['total_amount'];
        $newRemaining = max(0, $oldRemaining + ($newTotal - $oldTotal));

        $qarz->update([
            'type' => $validated['type'],
            'title' => $validated['title'],
            'total_amount' => $newTotal,
            'remaining_balance' => $newRemaining,
            'monthly_payment' => $validated['type'] === 'qist' ? $validated['monthly_payment'] : null,
            'due_date' => $validated['due_date'],
        ]);

        return redirect()->back()->with('success', 'Debt item updated successfully.');
    }

    public function destroy(Qarz $qarz): RedirectResponse
    {
        if ($this->isLocked(request())) {
            return redirect()->route('qarz.index')->with('error', 'Debt records are locked. Please unlock first.');
        }

        $qarz->delete();

        return redirect()->back()->with('success', 'Debt item deleted successfully.');
    }

    public function pay(Request $request, Qarz $qarz): RedirectResponse
    {
        if ($this->isLocked($request)) {
            return redirect()->route('qarz.index')->with('error', 'Debt records are locked. Please unlock first.');
        }

        $validated = $request->validate([
            'amount' => ['required', 'numeric', 'min:0.01'],
            'next_due_date' => ['required', 'date'],
        ]);

        $title = $qarz->title;
        $amount = round((float) $validated['amount'], 2);
        $nextDueDate = $validated['next_due_date'];
        $newRemaining = max(0, (float) $qarz->remaining_balance - $amount);

        DB::transaction(function () use ($qarz, $title, $amount, $nextDueDate, $newRemaining): void {
            Expense::create([
                'item_name' => "Qist: {$title}",
                'amount' => $amount,
                'category' => 'bills_utilities',
                'note' => "Installment payment for {$title}",
                'spent_on' => today()->toDateString(),
            ]);

            $qarz->remaining_balance = $newRemaining;
            $qarz->due_date = $nextDueDate;
            $qarz->save();
        });

        return redirect()->back()->with('success', 'Payment recorded successfully.');
    }

    private function isLocked(Request $request): bool
    {
        $lockEnabled = IncomeLock::where('user_id', auth()->id())->exists();
        if (! $lockEnabled) {
            return false;
        }

        $sessionVal = $request->session()->get("income_unlocked_for_user_" . auth()->id(), false);
        $sessionUnlocked = false;
        if ($sessionVal === true) {
            $sessionUnlocked = true;
        } elseif (is_numeric($sessionVal)) {
            $sessionUnlocked = ((int) $sessionVal) > time();
        }

        $oneTimeUnlocked = $request->query('unlocked') === '1' || $request->query('unlocked') === 'true';

        return ! ($sessionUnlocked || $oneTimeUnlocked);
    }
}
