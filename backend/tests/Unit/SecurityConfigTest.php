<?php

namespace Tests\Unit;

use App\Models\Expense;
use PHPUnit\Framework\TestCase;

class SecurityConfigTest extends TestCase
{
    public function test_expense_model_never_allows_user_id_mass_assignment(): void
    {
        $model = new Expense;

        $this->assertNotContains('user_id', $model->getFillable());
    }
}
