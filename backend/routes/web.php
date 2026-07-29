<?php

use App\Http\Controllers\AuthController;
use App\Http\Controllers\DashboardController;
use App\Http\Controllers\ExpenseController;
use App\Http\Controllers\IncomeController;
use App\Http\Controllers\IncomeLockController;
use App\Http\Controllers\ProfileController;
use App\Http\Controllers\QarzController;
use App\Http\Middleware\EnsureIncomeUnlocked;
use Illuminate\Support\Facades\Route;

use App\Http\Controllers\SettingsController;

Route::redirect('/', '/expenses');

Route::get('/ping', fn () => response()->json(['status' => 'ok']))->middleware('throttle:10,10');

Route::middleware('guest')->group(function (): void {
    Route::get('/login', [AuthController::class, 'login'])->name('login');
    Route::get('/auth/google', [AuthController::class, 'redirectToGoogle'])->middleware('throttle:oauth')->name('auth.google.redirect');
    Route::get('/api/auth/google/callback', [AuthController::class, 'handleGoogleCallback'])->middleware('throttle:oauth')->name('auth.google.callback');
});

Route::middleware('auth')->group(function (): void {
    Route::get('/expenses', [ExpenseController::class, 'index'])->name('expenses.index');
    Route::post('/expenses', [ExpenseController::class, 'store'])->name('expenses.store');
    Route::patch('/expenses/{expense}', [ExpenseController::class, 'update'])->name('expenses.update');
    Route::delete('/expenses/{expense}', [ExpenseController::class, 'destroy'])->name('expenses.destroy');
    Route::get('/income', [IncomeController::class, 'index'])->name('income.index')->middleware(EnsureIncomeUnlocked::class);
    Route::post('/income', [IncomeController::class, 'store'])->name('income.store')->middleware(EnsureIncomeUnlocked::class);
    Route::patch('/income/{income}', [IncomeController::class, 'update'])->name('income.update')->middleware(EnsureIncomeUnlocked::class);
    Route::delete('/income/{income}', [IncomeController::class, 'destroy'])->name('income.destroy')->middleware(EnsureIncomeUnlocked::class);
    Route::post('/income/lock', [IncomeLockController::class, 'store'])->name('income.lock')->middleware(EnsureIncomeUnlocked::class);
    Route::post('/income/unlock', [IncomeLockController::class, 'unlock'])->name('income.unlock')->middleware(EnsureIncomeUnlocked::class);
    Route::post('/income/lock/clear', [IncomeLockController::class, 'clearUnlock'])->name('income.lock.clear')->middleware(EnsureIncomeUnlocked::class);
    Route::get('/qarz', [QarzController::class, 'index'])->name('qarz.index')->middleware(EnsureIncomeUnlocked::class);
    Route::post('/qarz', [QarzController::class, 'store'])->name('qarz.store')->middleware(EnsureIncomeUnlocked::class);
    Route::patch('/qarz/{qarz}', [QarzController::class, 'update'])->name('qarz.update')->middleware(EnsureIncomeUnlocked::class);
    Route::delete('/qarz/{qarz}', [QarzController::class, 'destroy'])->name('qarz.destroy')->middleware(EnsureIncomeUnlocked::class);
    Route::post('/qarz/{qarz}/pay', [QarzController::class, 'pay'])->name('qarz.pay')->middleware(EnsureIncomeUnlocked::class);
    Route::get('/dashboard', [DashboardController::class, 'index'])->name('dashboard');
    Route::get('/log', [ExpenseController::class, 'log'])->name('expenses.log');
    Route::get('/settings', [SettingsController::class, 'index'])->name('settings.index');
    Route::post('/settings/categories', [SettingsController::class, 'storeCategory'])->name('settings.categories.store');
    Route::delete('/settings/categories/{category}', [SettingsController::class, 'destroyCategory'])->name('settings.categories.destroy');
    Route::get('/settings/export', [SettingsController::class, 'export'])->name('settings.export');
    Route::post('/settings/import', [SettingsController::class, 'import'])->name('settings.import');
    Route::get('/profile', fn () => redirect()->route('settings.index'))->name('profile.edit');
    Route::patch('/profile', [ProfileController::class, 'update'])->name('profile.update');
    Route::post('/logout', [AuthController::class, 'logout'])->name('logout');
});
