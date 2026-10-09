<?php

namespace Tests\Feature;

use App\Models\Qarz;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class QarzLockTest extends TestCase
{
    use RefreshDatabase;

    public function test_locked_qarz_blocks_mutations(): void
    {
        $user = User::factory()->create();

        // Configure lock
        $this->actingAs($user)->post('/income/lock', [
            'action' => 'set',
            'passcode' => '123456',
            'passcode_confirmation' => '123456',
        ]);

        // POST while locked should be forbidden
        $response = $this->actingAs($user)->post('/qarz', [
            'type' => 'qarz',
            'title' => 'Test Debt',
            'total_amount' => '1000',
            'due_date' => now()->addMonth()->toDateString(),
        ]);

        $response->assertStatus(403);
    }

    public function test_unlocking_qarz_allows_viewing_and_adding_records(): void
    {
        $user = User::factory()->create();

        // Configure lock
        $this->actingAs($user)->post('/income/lock', [
            'action' => 'set',
            'passcode' => '123456',
            'passcode_confirmation' => '123456',
        ]);

        // Unlock with redirect to qarz.index
        $unlockResponse = $this->actingAs($user)->post('/income/unlock', [
            'passcode' => '123456',
            'redirect_route' => 'qarz.index',
        ]);

        $unlockResponse->assertRedirect('http://localhost:5000/qarz?unlocked=1');

        // Can now add debt
        $response = $this->actingAs($user)->post('/qarz?unlocked=1', [
            'type' => 'qarz',
            'title' => 'Car Loan',
            'total_amount' => '5000',
            'due_date' => now()->addMonth()->toDateString(),
        ]);

        $response->assertRedirect();
        $this->assertCount(1, Qarz::query()->where('user_id', $user->id)->get());
    }

    public function test_debt_can_be_deleted(): void
    {
        $user = User::factory()->create();

        $this->actingAs($user);

        $qarz = Qarz::create([
            'type' => 'qarz',
            'title' => 'Personal Loan',
            'total_amount' => 500,
            'remaining_balance' => 500,
            'due_date' => now()->addMonth()->toDateString(),
        ]);

        $response = $this->delete("/qarz/{$qarz->id}");
        $response->assertRedirect();
        $this->assertDatabaseMissing('qarzs', ['id' => $qarz->id]);
    }
}

