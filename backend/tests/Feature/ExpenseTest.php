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
        $this->assertTrue($expense->subtract_from_income);
    }

    public function test_expense_with_subtract_from_income_causes_income_to_become_negative_when_zero(): void
    {
        $user = User::factory()->create();

        // No income recorded (gross income = 0)
        $this->actingAs($user)->post('/expenses', [
            'item_name' => 'Groceries',
            'amount' => '50.00',
            'category' => 'shopping',
            'spent_on' => now()->toDateString(),
            'subtract_from_income' => true,
        ])->assertRedirect('/expenses');

        $response = $this->actingAs($user)->get('/income');
        $response->assertOk();
        $response->assertInertia(fn ($page) => $page
            ->component('Income/Index')
            ->where('totalIncome', -50)
            ->where('grossIncome', 0)
            ->where('deductedExpenses', 50)
        );
    }

    public function test_expense_with_subtract_from_income_false_does_not_deduct(): void
    {
        $user = User::factory()->create();

        $this->actingAs($user)->post('/expenses', [
            'item_name' => 'Gift',
            'amount' => '30.00',
            'category' => 'gifts',
            'spent_on' => now()->toDateString(),
            'subtract_from_income' => false,
        ])->assertRedirect('/expenses');

        $response = $this->actingAs($user)->get('/income');
        $response->assertOk();
        $response->assertInertia(fn ($page) => $page
            ->component('Income/Index')
            ->where('totalIncome', 0)
            ->where('deductedExpenses', 0)
        );
    }
}
