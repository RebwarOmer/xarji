<?php

namespace Database\Seeders;

use App\Models\Expense;
use App\Models\User;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    use WithoutModelEvents;

    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        $users = collect([
            ['name' => 'Ava Moreno', 'email' => 'ava@example.test', 'google_id' => 'seed-google-ava'],
            ['name' => 'Noah Brooks', 'email' => 'noah@example.test', 'google_id' => 'seed-google-noah'],
        ])->map(fn (array $attributes) => User::create([...$attributes, 'password' => null]));

        $items = [['Groceries', 48.60], ['Coffee', 4.75], ['Fuel', 52.10], ['Lunch', 13.40], ['Books', 22.00], ['Pharmacy', 17.85]];
        Expense::withoutEvents(function () use ($users, $items): void {
            foreach ($users as $userIndex => $user) {
                foreach (range(0, 34) as $daysAgo) {
                    if (($daysAgo + $userIndex) % 3 === 0) {
                        continue;
                    }
                    [$item, $base] = $items[($daysAgo + $userIndex) % count($items)];
                    $quantity = ($daysAgo % 4) + 1;
                    $total = round($base + (($daysAgo % 5) * 1.35), 2);
                    $expense = new Expense([
                        'item_name' => $item,
                        'quantity' => $quantity,
                        'unit_price' => round($total / $quantity, 2),
                        'total_price' => $total,
                        'spent_on' => now()->subDays($daysAgo)->toDateString(),
                    ]);
                    $expense->user_id = $user->id;
                    $expense->save();
                }
            }
        });
    }
}
