<?php

namespace App\Http\Controllers;

use App\Http\Requests\SetIncomeLockRequest;
use App\Http\Requests\UnlockIncomeRequest;
use App\Models\IncomeLock;
use Illuminate\Http\RedirectResponse;
use Illuminate\Support\Facades\Hash;
use Illuminate\Http\Request;

class IncomeLockController extends Controller
{
    public function store(SetIncomeLockRequest $request): RedirectResponse
    {
        $user = $request->user();
        $action = $request->string('action')->toString();
        $lock = IncomeLock::firstOrNew(['user_id' => $user->id]);

        if ($action === 'set') {
            if ($lock->exists && $lock->passcode_hash !== null) {
                return back()->with('error', 'Income is already locked.');
            }

            $lock->passcode_hash = Hash::make($request->string('passcode')->toString());
            $lock->failed_attempts = 0;
            $lock->locked_until = null;
            $lock->save();

            // Ensure the session does not remain unlocked after setting a new passcode.
            $request->session()->forget($this->sessionKey($user->id));

            return to_route('income.index')->with('success', 'Income locked.');
        }

        if (!$lock->exists || $lock->passcode_hash === null) {
            return back()->with('error', 'No income lock is currently set.');
        }

        $currentPasscode = $request->string('current_passcode')->toString();
        if (! $this->verifyPasscode($lock, $currentPasscode)) {
            return back()->with('error', 'Current passcode is incorrect.');
        }

        if ($action === 'change') {
            $lock->passcode_hash = Hash::make($request->string('passcode')->toString());
            $lock->failed_attempts = 0;
            $lock->locked_until = null;
            $lock->save();

            // Do not persist an "unlocked" session when changing the passcode.
            return to_route('income.index')->with('success', 'Income passcode changed.');
        }

        if ($action === 'disable') {
            $lock->delete();
            $request->session()->forget($this->sessionKey($user->id));

            return to_route('income.index')->with('success', 'Income lock disabled.');
        }

        return back()->with('error', 'Unable to update income lock.');
    }

    public function unlock(UnlockIncomeRequest $request): RedirectResponse
    {
        $user = $request->user();
        $lock = IncomeLock::where('user_id', $user->id)->first();

        if ($lock === null || $lock->passcode_hash === null) {
            return to_route('income.index')->with('error', 'No income lock is configured.');
        }

        if ($lock->locked_until !== null && $lock->locked_until->isFuture()) {
            return back()->with('error', 'Too many incorrect attempts. Try again later.');
        }

        $passcode = $request->string('passcode')->toString();
        if (! Hash::check($passcode, $lock->passcode_hash)) {
            $lock->failed_attempts = $lock->failed_attempts + 1;
            if ($lock->failed_attempts >= 5) {
                $lock->failed_attempts = 0;
                $lock->locked_until = now()->addMinutes(5);
            }
            $lock->save();

            return back()->with('error', 'Incorrect passcode.');
        }

        $lock->failed_attempts = 0;
        $lock->locked_until = null;
        $lock->save();

        // Persist an "unlocked" session flag while the user remains on the
        // Income page. The frontend will clear this flag when the user leaves
        // the page so access is restricted again.
        $request->session()->put($this->sessionKey($user->id), true);

        return to_route('income.index', ['unlocked' => 1])->with('success', 'Income unlocked for this view.');
    }

    public function clearUnlock(Request $request)
    {
        $user = $request->user();
        if ($user !== null) {
            $request->session()->forget($this->sessionKey($user->id));
        }

        return response()->noContent();
    }

    private function verifyPasscode(IncomeLock $lock, string $passcode): bool
    {
        if ($lock->locked_until !== null && $lock->locked_until->isFuture()) {
            return false;
        }

        if (! Hash::check($passcode, $lock->passcode_hash)) {
            $lock->failed_attempts = $lock->failed_attempts + 1;
            if ($lock->failed_attempts >= 5) {
                $lock->failed_attempts = 0;
                $lock->locked_until = now()->addMinutes(5);
            }
            $lock->save();

            return false;
        }

        $lock->failed_attempts = 0;
        $lock->locked_until = null;
        $lock->save();

        return true;
    }

    private function sessionKey(int $userId): string
    {
        return "income_unlocked_for_user_{$userId}";
    }
}
