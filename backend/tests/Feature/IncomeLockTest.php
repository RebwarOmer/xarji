<?php

namespace Tests\Feature;

use App\Models\Income;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class IncomeLockTest extends TestCase
{
    use RefreshDatabase;

    public function test_locked_income_routes_are_blocked_without_unlock(): void
    {
        $user = User::factory()->create();

        $this->actingAs($user)->post('/income/lock', [
            'action' => 'set',
            'passcode' => '123456',
            'passcode_confirmation' => '123456',
        ]);

        $response = $this->actingAs($user)->post('/income', [
            'source' => 'Test income',
            'amount' => '100.00',
            'received_on' => now()->toDateString(),
        ]);

        $response->assertStatus(403);
    }

    public function test_unlocking_income_allows_income_routes_for_session(): void
    {
        $user = User::factory()->create();

        $this->actingAs($user)->post('/income/lock', [
            'action' => 'set',
            'passcode' => '123456',
            'passcode_confirmation' => '123456',
        ]);

        $unlockResponse = $this->actingAs($user)->post('/income/unlock', [
            'passcode' => '123456',
        ]);

        $unlockResponse->assertRedirect('/income?unlocked=1');

        $response = $this->actingAs($user)->post('/income', [
            'source' => 'Unlocked income',
            'amount' => '150.00',
            'received_on' => now()->toDateString(),
        ]);

        $response->assertRedirect('/income');
        $income = Income::withoutGlobalScope('owner')->where('user_id', $user->id)->firstOrFail();
        $this->assertSame('Unlocked income', $income->source);
    }

    public function test_income_lock_state_is_user_scoped(): void
    {
        $owner = User::factory()->create();
        $otherUser = User::factory()->create();

        $this->actingAs($owner)->post('/income/lock', [
            'action' => 'set',
            'passcode' => '123456',
            'passcode_confirmation' => '123456',
        ]);

        $response = $this->actingAs($otherUser)->post('/income', [
            'source' => 'Other user income',
            'amount' => '50.00',
            'received_on' => now()->toDateString(),
        ]);

        $response->assertRedirect('/income');
        $income = Income::withoutGlobalScope('owner')->where('user_id', $otherUser->id)->firstOrFail();
        $this->assertSame('Other user income', $income->source);
    }
}
