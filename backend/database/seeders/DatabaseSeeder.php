<?php

namespace Database\Seeders;

use App\Models\Expense;
use App\Models\Income;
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
                    $total = round($base + (($daysAgo % 5) * 1.35), 2);
                    $categories = ['food_drinks', 'transportation', 'shopping', 'health', 'entertainment'];
                    $notes = [null, 'Shared with the team', 'Needed for the week', 'Picked up after work', null];
                    $expense = new Expense([
                        'item_name' => $item,
                        'amount' => $total,
                        'category' => $categories[$daysAgo % count($categories)],
                        'note' => $daysAgo % 3 === 0 ? $notes[$daysAgo % count($notes)] : null,
                        'spent_on' => now()->subDays($daysAgo)->toDateString(),
                    ]);
                    $expense->user_id = $user->id;
                    $expense->save();
                }
            }
        });

        Income::withoutEvents(function () use ($users): void {
            foreach ($users as $userIndex => $user) {
                foreach (range(0, 10) as $weeksAgo) {
                    if ($weeksAgo % 2 === 0) {
                        continue;
                    }
                    $income = new Income([
                        'source' => $userIndex === 0 ? 'Salary' : 'Freelance',
                        'amount' => round(1800 + ($weeksAgo * 75) + ($userIndex * 250), 2),
                        'note' => $weeksAgo % 3 === 0 ? 'Received on payday' : null,
                        'received_on' => now()->subWeeks($weeksAgo)->toDateString(),
                    ]);
                    $income->user_id = $user->id;
                    $income->save();
                }
            }
        });
    }
}
