<?php

namespace App\Http\Controllers;

use App\Models\User;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Log;
use Inertia\Inertia;
use Inertia\Response;
use Laravel\Socialite\Facades\Socialite;
use Throwable;

class AuthController extends Controller
{
    public function login(): Response|RedirectResponse
    {
        return Auth::check()
            ? redirect()->route('expenses.index')
            : Inertia::render('Auth/Login');
    }

    public function redirectToGoogle(): RedirectResponse
    {
        return Socialite::driver('google')->redirect();
    }

    public function handleGoogleCallback(Request $request): RedirectResponse
    {
        try {
            $googleUser = Socialite::driver('google')->user();

            if (! $googleUser->getId() || ! $googleUser->getEmail()) {
                throw new \RuntimeException('Google did not provide a usable identity.');
            }

            $user = User::firstOrCreate(
                ['google_id' => $googleUser->getId()],
                [
                    'name' => $googleUser->getName() ?: $googleUser->getNickname() ?: 'Google user',
                    'email' => $googleUser->getEmail(),
                    'password' => null,
                ]
            );

            Auth::login($user, true);
            $request->session()->regenerate();

            return redirect()->intended(route('expenses.index'));
        } catch (Throwable $exception) {
            Log::warning('Google OAuth authentication failed.', [
                'ip' => $request->ip(),
                'exception' => $exception::class,
                'message' => $exception->getMessage(),
            ]);

            if (app()->environment('local')) {
                throw $exception;
            }

            return redirect()->route('login')->with('error', 'Google sign-in could not be completed. Please try again.');
        }
    }

    public function logout(Request $request): RedirectResponse
    {
        Auth::logout();
        $request->session()->invalidate();
        $request->session()->regenerateToken();

        return redirect()->route('login');
    }
}
