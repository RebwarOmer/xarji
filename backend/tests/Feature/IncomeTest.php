<?php

namespace Tests\Feature;

use App\Models\Income;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class IncomeTest extends TestCase
{
    use RefreshDatabase;

    public function test_income_can_be_created_for_the_authenticated_user(): void
    {
        $user = User::factory()->create();

        $response = $this->actingAs($user)->post('/income', [
            'source' => 'Salary',
            'amount' => '2500.50',
            'note' => 'Monthly pay',
            'received_on' => now()->toDateString(),
        ]);

        $response->assertRedirect('/expenses');

        $income = Income::query()->where('user_id', $user->id)->firstOrFail();
        $this->assertSame('Salary', $income->source);
        $this->assertSame(2500.5, (float) $income->amount);
        $this->assertSame('Monthly pay', $income->note);
    }

    public function test_user_cannot_update_another_users_income(): void
    {
        $owner = User::factory()->create();
        $otherUser = User::factory()->create();

        $income = $this->actingAs($owner)->post('/income', [
            'source' => 'Freelance',
            'amount' => '120.00',
            'received_on' => now()->toDateString(),
        ])->baseResponse;

        $income = Income::query()->where('user_id', $owner->id)->latest()->firstOrFail();

        $response = $this->actingAs($otherUser)->patch('/income/'.$income->id, [
            'source' => 'Hacked',
            'amount' => '1.00',
        ]);

        $response->assertForbidden();
    }
}
