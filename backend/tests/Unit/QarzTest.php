<?php

namespace Tests\Unit;

use PHPUnit\Framework\TestCase;

class QarzTest extends TestCase
{
    public function test_total_amount_edit_recalculates_remaining_balance_correctly(): void
    {
        $oldTotal = 1000.0;
        $oldRemaining = 400.0; // User already paid 600

        // Increase total amount to 1200 (+200)
        $newTotal = 1200.0;
        $newRemaining = max(0.0, $oldRemaining + ($newTotal - $oldTotal));
        $this->assertEquals(600.0, $newRemaining);

        // Decrease total amount to 500 (-500)
        $newTotal2 = 500.0;
        $newRemaining2 = max(0.0, $oldRemaining + ($newTotal2 - $oldTotal));
        $this->assertEquals(0.0, $newRemaining2);
    }

    public function test_payment_deduction_calculates_new_remaining_balance(): void
    {
        $oldRemaining = 500.0;
        $payment = 200.0;

        $newRemaining = max(0.0, $oldRemaining - $payment);
        $this->assertEquals(300.0, $newRemaining);

        // Overpayment scenario caps at 0
        $overpayment = 400.0;
        $newRemaining2 = max(0.0, $newRemaining - $overpayment);
        $this->assertEquals(0.0, $newRemaining2);
    }
}
