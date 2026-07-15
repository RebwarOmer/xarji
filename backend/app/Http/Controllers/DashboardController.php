<?php

namespace App\Http\Controllers;

use App\Models\Expense;
use Carbon\Carbon;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Log;
use Inertia\Inertia;
use Inertia\Response;

class DashboardController extends Controller
{
    public function index(Request $request): Response|JsonResponse
    {
        if ($request->boolean('debug')) {
            return $this->debugDashboard($request);
        }

        [$range, $start, $end] = $this->range($request);
        Log::debug('Dashboard request started.', ['range' => $range, 'start' => $start, 'end' => $end]);

        $expenses = Expense::query()->whereBetween('spent_on', [$start, $end])->get();
        Log::debug('Loaded expenses for dashboard.', ['count' => $expenses->count()]);

        $daily = collect(Carbon::parse($start)->daysUntil(Carbon::parse($end)))
            ->map(fn (Carbon $date) => ['date' => $date->toDateString(), 'label' => $date->format('M j'), 'amount' => 0.0])
            ->keyBy('date');

        $items = [];
        foreach ($expenses as $expense) {
            $amount = (float) $expense->total_price;
            $day = $expense->spent_on->toDateString();
            $dayData = $daily->get($day);

            if ($dayData === null) {
                Log::warning('Dashboard expense date missing from daily bucket.', ['expense_id' => $expense->id, 'spent_on' => $day]);
                continue;
            }

            $dayData = [
                'date' => $dayData['date'],
                'label' => $dayData['label'],
                'amount' => $dayData['amount'] + $amount,
            ];
            $daily->put($day, $dayData);

            $item = trim($expense->item_name);
            $key = mb_strtolower($item);
            $items[$key] ??= ['name' => $item, 'total' => 0.0, 'count' => 0];
            $items[$key]['total'] += $amount;
            $items[$key]['count']++;
        }

        Log::debug('Dashboard computation completed.', ['daily_count' => $daily->count(), 'item_count' => count($items)]);

        $daily = $daily->values()->map(fn (array $day) => [...$day, 'amount' => round($day['amount'], 2)]);
        $max = max(1, $daily->max('amount'));
        $bars = $daily->values()->map(fn (array $day, int $index) => [
            'label' => $day['label'],
            'amount' => $day['amount'],
            'x' => 12 + ($index * (276 / max(1, $daily->count()))),
            'width' => max(4, (276 / max(1, $daily->count())) - 4),
            'height' => round(($day['amount'] / $max) * 148, 2),
        ]);
        $topItems = collect($items)->sortByDesc('total')->values()->map(fn (array $item) => [
            ...$item,
            'total' => round($item['total'], 2),
        ]);
        $total = round($expenses->sum(fn (Expense $expense) => (float) $expense->total_price), 2);
        $activeDays = $daily->filter(fn (array $day) => $day['amount'] > 0)->count();
        $largestPurchase = $expenses->sortByDesc(fn (Expense $expense) => (float) $expense->total_price)->first();
        $mostFrequent = $topItems->sortByDesc('count')->first();

        return Inertia::render('Dashboard/Index', [
            'range' => $range,
            'start' => $start,
            'end' => $end,
            'summary' => [
                'total' => $total,
                'count' => $expenses->count(),
                'average' => $expenses->isEmpty() ? 0 : round($total / $expenses->count(), 2),
                'active_days' => $activeDays,
                'daily_average' => $activeDays === 0 ? 0 : round($total / $activeDays, 2),
            ],
            'bars' => $bars,
            'topItems' => $topItems->take(5)->values(),
            'donutSlices' => $this->donutSlices($topItems, $total),
            'insights' => [
                'largest_purchase' => $largestPurchase ? [
                    'item' => $largestPurchase->item_name,
                    'amount' => round((float) $largestPurchase->total_price, 2),
                    'date' => $largestPurchase->spent_on->toDateString(),
                ] : null,
                'most_frequent' => $mostFrequent ? ['item' => $mostFrequent['name'], 'count' => $mostFrequent['count']] : null,
            ],
        ]);
    }

    private function debugDashboard(Request $request): JsonResponse
    {
        try {
            $user = Auth::user();
            $authId = Auth::id();
            $authChecked = Auth::check();

            [$range, $start, $end] = $this->range($request);
            $expenses = Expense::query()->whereBetween('spent_on', [$start, $end])->get();
            $daily = collect(Carbon::parse($start)->daysUntil(Carbon::parse($end)))
                ->map(fn (Carbon $date) => ['date' => $date->toDateString(), 'label' => $date->format('M j'), 'amount' => 0.0])
                ->keyBy('date');

            $items = [];
            foreach ($expenses as $expense) {
                $amount = (float) $expense->total_price;
                $day = $expense->spent_on->toDateString();
                $dayData = $daily->get($day);

                $items[] = [
                    'id' => $expense->id,
                    'spent_on' => $day,
                    'item_name' => $expense->item_name,
                    'amount' => $amount,
                    'daily_bucket_exists' => $dayData !== null,
                ];

                if ($dayData === null) {
                    continue;
                }

                $dayData = [
                    'date' => $dayData['date'],
                    'label' => $dayData['label'],
                    'amount' => $dayData['amount'] + $amount,
                ];

                $daily->put($day, $dayData);
            }

            return response()->json([
                'debug' => true,
                'auth' => [
                    'check' => $authChecked,
                    'id' => $authId,
                    'user' => $user ? $user->only(['id', 'name', 'email']) : null,
                ],
                'range' => $range,
                'start' => $start,
                'end' => $end,
                'expense_count' => $expenses->count(),
                'expenses' => $items,
                'daily_keys' => $daily->keys()->all(),
                'daily' => $daily->values()->all(),
                'item_count' => count($items),
            ]);
        } catch (Throwable $exception) {
            return response()->json([
                'debug' => true,
                'error' => [
                    'message' => $exception->getMessage(),
                    'class' => get_class($exception),
                    'trace' => $exception->getTraceAsString(),
                ],
            ], 500);
        }
    }

    private function range(Request $request): array
    {
        $range = $request->string('range')->toString();

        if ($range === 'custom' && $request->filled(['start', 'end'])) {
            $start = Carbon::parse($request->string('start'))->startOfDay();
            $end = Carbon::parse($request->string('end'))->endOfDay();
            abort_if($start->gt($end) || $start->diffInDays($end) > 366, 422, 'Choose a valid range up to one year.');

            return ['custom', $start->toDateString(), $end->toDateString()];
        }

        if ($range === 'month') {
            return ['month', now()->startOfMonth()->toDateString(), now()->endOfMonth()->toDateString()];
        }

        return ['week', now()->startOfWeek()->toDateString(), now()->endOfWeek()->toDateString()];
    }

    private function donutSlices($items, float $total): array
    {
        if ($total <= 0) {
            return [];
        }

        $palette = ['#b8f4d2', '#ff947a', '#94b8ff', '#d8b4fe', '#fcd34d'];
        $slices = $items->take(4)->values()->all();
        $remaining = $items->skip(4)->sum('total');
        if ($remaining > 0) {
            $slices[] = ['name' => 'Other', 'total' => $remaining, 'count' => $items->skip(4)->sum('count')];
        }

        $start = -90.0;

        return collect($slices)->map(function (array $slice, int $index) use (&$start, $total, $palette): array {
            $share = $slice['total'] / $total;
            $end = $start + (360 * $share);
            $path = $share >= 0.9999 ? 'M 60 15 a 45 45 0 1 1 0 90 a 45 45 0 1 1 0 -90' : $this->arcPath($start, $end);
            $start = $end;

            return [
                'label' => $slice['name'],
                'total' => round($slice['total'], 2),
                'percent' => round($share * 100, 1),
                'color' => $palette[$index],
                'path' => $path,
            ];
        })->all();
    }

    private function arcPath(float $start, float $end): string
    {
        $radius = 45;
        $startRadians = deg2rad($start);
        $endRadians = deg2rad($end);
        $x1 = round(60 + ($radius * cos($startRadians)), 3);
        $y1 = round(60 + ($radius * sin($startRadians)), 3);
        $x2 = round(60 + ($radius * cos($endRadians)), 3);
        $y2 = round(60 + ($radius * sin($endRadians)), 3);
        $largeArc = ($end - $start) > 180 ? 1 : 0;

        return "M 60 60 L {$x1} {$y1} A {$radius} {$radius} 0 {$largeArc} 1 {$x2} {$y2} Z";
    }
}
