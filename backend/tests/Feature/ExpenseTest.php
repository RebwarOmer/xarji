<?php

namespace Tests\Feature;

use App\Models\Expense;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class ExpenseTest extends TestCase
{
    use RefreshDatabase;

    public function test_expenses_can_be_created_with_category_and_note_and_amount(): void
    {
        $user = User::factory()->create();

        $response = $this->actingAs($user)->post('/expenses', [
            'item_name' => 'Lunch',
            'amount' => '12.50',
            'category' => 'food_drinks',
            'note' => 'Team lunch',
            'spent_on' => now()->toDateString(),
        ]);

        $response->assertRedirect('/expenses');

        $expense = Expense::query()->where('user_id', $user->id)->firstOrFail();
        $this->assertSame('Lunch', $expense->item_name);
        $this->assertSame(12.5, (float) $expense->amount);
        $this->assertSame('food_drinks', $expense->category);
        $this->assertSame('Team lunch', $expense->note);
    }
}
