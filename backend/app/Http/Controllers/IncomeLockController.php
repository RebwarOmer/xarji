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

        $targetRoute = $request->input('redirect_route');
        if (! in_array($targetRoute, ['income.index', 'qarz.index', 'settings.index'], true)) {
            $targetRoute = 'settings.index';
        }

        if ($action === 'set') {
            if ($lock->exists && $lock->passcode_hash !== null) {
                return back()->with('error', 'Lock is already set.');
            }

            $lock->passcode_hash = Hash::make($request->string('passcode')->toString());
            $lock->failed_attempts = 0;
            $lock->locked_until = null;
            $lock->save();

            // Ensure the session does not remain unlocked after setting a new passcode.
            $request->session()->forget($this->sessionKey($user->id));

            return to_route($targetRoute)->with('success', 'Lock set successfully.');
        }

        if (!$lock->exists || $lock->passcode_hash === null) {
            return back()->with('error', 'No lock is currently set.');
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
            return to_route($targetRoute)->with('success', 'Passcode changed successfully.');
        }

        if ($action === 'disable') {
            $lock->delete();
            $request->session()->forget($this->sessionKey($user->id));

            return to_route($targetRoute)->with('success', 'Lock disabled.');
        }

        return back()->with('error', 'Unable to update lock.');
    }

    public function unlock(UnlockIncomeRequest $request): RedirectResponse
    {
        $user = $request->user();
        $lock = IncomeLock::where('user_id', $user->id)->first();
        $targetRoute = $request->input('redirect_route');
        if (! in_array($targetRoute, ['income.index', 'qarz.index'], true)) {
            $targetRoute = 'income.index';
        }

        if ($lock === null || $lock->passcode_hash === null) {
            return to_route($targetRoute)->with('error', 'No lock is configured.');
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

        $request->session()->put($this->sessionKey($user->id), true);

        return to_route($targetRoute, ['unlocked' => 1])->with('success', 'Unlocked for this view.');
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
