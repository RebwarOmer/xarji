<?php

namespace App\Http\Middleware;

use App\Models\IncomeLock;
use Closure;
use Illuminate\Http\Request;
use Inertia\Inertia;

class EnsureIncomeUnlocked
{
    public function handle(Request $request, Closure $next)
    {
        $user = $request->user();

        if ($user === null) {
            return $next($request);
        }

        $lock = IncomeLock::where('user_id', $user->id)->first();
        if ($lock === null || $lock->passcode_hash === null) {
            return $next($request);
        }

        $routeName = $request->route()?->getName();
        $unlockedValue = $request->session()->get($this->sessionKey($user->id), false);
        $unlocked = false;
        if ($unlockedValue === true) {
            $unlocked = true;
        } elseif (is_numeric($unlockedValue)) {
            // numeric value is a timestamp until which unlock is valid
            $unlocked = ((int) $unlockedValue) > time();
            if (! $unlocked) {
                $request->session()->forget($this->sessionKey($user->id));
            }
        }

        if (in_array($routeName, ['income.unlock', 'income.lock', 'income.lock.clear'], true)) {
            return $next($request);
        }

        // Allow a one-time unlock via a query parameter (set by the unlock
        // route) or a session unlock set by the unlock handler. If unlocked,
        // allow the request for any income route (index, store, update,
        // destroy). Otherwise render the locked index view for browser
        // requests and return 403 for API/XHR requests.
        $queryUnlocked = $request->query('unlocked') === '1' || $request->query('unlocked') === 'true';
        if ($unlocked || $queryUnlocked) {
            return $next($request);
        }

        if (! $request->isMethod('GET') || $request->wantsJson() || $request->expectsJson()) {
            abort(403, 'Access is locked.');
        }

        if (str_starts_with($routeName ?? '', 'qarz.')) {
            return Inertia::render('Qarz/Index', [
                'qarzs' => [],
                'lockEnabled' => true,
                'locked' => true,
            ]);
        }

        return Inertia::render('Income/Index', [
            'incomes' => [],
            'totalIncome' => 0,
            'todayTotal' => 0,
            'today' => today()->toDateString(),
            'lockEnabled' => true,
            'locked' => true,
        ]);
    }

    private function sessionKey(int $userId): string
    {
        return "income_unlocked_for_user_{$userId}";
    }
}
