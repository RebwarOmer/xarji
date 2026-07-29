<?php

namespace App\Http\Controllers;

use App\Models\Category;
use App\Models\Expense;
use App\Models\Income;
use App\Models\Qarz;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Inertia\Inertia;
use Inertia\Response;

class SettingsController extends Controller
{
    public const DEFAULT_CATEGORIES = [
        ['slug' => 'food_drinks', 'name' => 'Food & Drinks', 'icon' => 'Utensils', 'is_default' => true],
        ['slug' => 'transportation', 'name' => 'Transportation', 'icon' => 'Car', 'is_default' => true],
        ['slug' => 'housing', 'name' => 'Housing', 'icon' => 'Home', 'is_default' => true],
        ['slug' => 'bills_utilities', 'name' => 'Bills & Utilities', 'icon' => 'Receipt', 'is_default' => true],
        ['slug' => 'entertainment', 'name' => 'Entertainment', 'icon' => 'Music4', 'is_default' => true],
        ['slug' => 'shopping', 'name' => 'Shopping', 'icon' => 'ShoppingBag', 'is_default' => true],
        ['slug' => 'health', 'name' => 'Health', 'icon' => 'HeartPulse', 'is_default' => true],
        ['slug' => 'education', 'name' => 'Education', 'icon' => 'BookOpen', 'is_default' => true],
        ['slug' => 'travel', 'name' => 'Travel', 'icon' => 'Plane', 'is_default' => true],
        ['slug' => 'work', 'name' => 'Work', 'icon' => 'BriefcaseBusiness', 'is_default' => true],
        ['slug' => 'gifts', 'name' => 'Gifts', 'icon' => 'Gift', 'is_default' => true],
        ['slug' => 'other', 'name' => 'Other', 'icon' => 'CircleHelp', 'is_default' => true],
    ];

    public function index(Request $request): Response
    {
        $customCategories = Category::all()->map(fn (Category $cat) => [
            'id' => $cat->id,
            'slug' => $cat->slug,
            'name' => $cat->name,
            'icon' => $cat->icon,
            'is_default' => false,
        ]);

        $allCategories = collect(self::DEFAULT_CATEGORIES)->concat($customCategories);

        $lockEnabled = \App\Models\IncomeLock::where('user_id', $request->user()->id)->whereNotNull('passcode_hash')->exists();

        return Inertia::render('Settings/Index', [
            'user' => [
                'name' => $request->user()->name,
                'email' => $request->user()->email,
            ],
            'categories' => $allCategories,
            'customCategories' => $customCategories,
            'lockEnabled' => $lockEnabled,
        ]);
    }

    public function storeCategory(Request $request): RedirectResponse
    {
        $validated = $request->validate([
            'name' => ['required', 'string', 'max:50'],
            'icon' => ['required', 'string', 'max:50'],
        ]);

        $slug = Str::slug($validated['name'], '_');

        Category::create([
            'name' => $validated['name'],
            'slug' => $slug,
            'icon' => $validated['icon'],
        ]);

        return redirect()->back()->with('success', 'Category created successfully.');
    }

    public function destroyCategory(Category $category): RedirectResponse
    {
        $category->delete();

        return redirect()->back()->with('success', 'Category deleted successfully.');
    }

    public function export(): \Symfony\Component\HttpFoundation\StreamedResponse
    {
        $user = auth()->user();

        $data = [
            'version' => 1,
            'exported_at' => now()->toIso8601String(),
            'user' => [
                'name' => $user->name,
                'email' => $user->email,
            ],
            'incomes' => Income::all()->map(fn ($i) => [
                'source' => $i->source,
                'amount' => (float) $i->amount,
                'note' => $i->note,
                'received_on' => $i->received_on?->format('Y-m-d'),
                'created_at' => $i->created_at?->toIso8601String(),
            ]),
            'expenses' => Expense::all()->map(fn ($e) => [
                'item_name' => $e->item_name,
                'amount' => (float) $e->amount,
                'category' => $e->category,
                'note' => $e->note,
                'spent_on' => $e->spent_on?->format('Y-m-d'),
                'created_at' => $e->created_at?->toIso8601String(),
            ]),
            'qarzs' => Qarz::all()->map(fn ($q) => [
                'type' => $q->type,
                'title' => $q->title,
                'total_amount' => (float) $q->total_amount,
                'remaining_balance' => (float) $q->remaining_balance,
                'monthly_payment' => $q->monthly_payment !== null ? (float) $q->monthly_payment : null,
                'due_date' => $q->due_date?->format('Y-m-d'),
                'created_at' => $q->created_at?->toIso8601String(),
            ]),
            'categories' => Category::all()->map(fn ($c) => [
                'name' => $c->name,
                'slug' => $c->slug,
                'icon' => $c->icon,
            ]),
        ];

        $filename = 'xarji_backup_' . now()->format('Y-m-d') . '.json';
        $json = json_encode($data, JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE);

        return response()->streamDownload(function () use ($json): void {
            echo $json;
        }, $filename, [
            'Content-Type' => 'application/json',
        ]);
    }

    public function import(Request $request): RedirectResponse
    {
        $request->validate([
            'backup_file' => ['required', 'file'],
        ]);

        $content = file_get_contents($request->file('backup_file')->getRealPath());
        $data = json_decode($content, true);

        if (! is_array($data)) {
            return back()->with('error', 'Invalid JSON backup file.');
        }

        DB::transaction(function () use ($data): void {
            if (isset($data['incomes']) && is_array($data['incomes'])) {
                foreach ($data['incomes'] as $item) {
                    if (! empty($item['source']) && isset($item['amount'])) {
                        Income::create([
                            'source' => $item['source'],
                            'amount' => $item['amount'],
                            'note' => $item['note'] ?? null,
                            'received_on' => $item['received_on'] ?? today()->toDateString(),
                        ]);
                    }
                }
            }

            if (isset($data['expenses']) && is_array($data['expenses'])) {
                foreach ($data['expenses'] as $item) {
                    if (! empty($item['item_name']) && isset($item['amount'])) {
                        Expense::create([
                            'item_name' => $item['item_name'],
                            'amount' => $item['amount'],
                            'category' => $item['category'] ?? 'other',
                            'note' => $item['note'] ?? null,
                            'spent_on' => $item['spent_on'] ?? today()->toDateString(),
                        ]);
                    }
                }
            }

            if (isset($data['qarzs']) && is_array($data['qarzs'])) {
                foreach ($data['qarzs'] as $item) {
                    if (! empty($item['title']) && isset($item['total_amount'])) {
                        Qarz::create([
                            'type' => $item['type'] ?? 'qarz',
                            'title' => $item['title'],
                            'total_amount' => $item['total_amount'],
                            'remaining_balance' => $item['remaining_balance'] ?? $item['total_amount'],
                            'monthly_payment' => $item['monthly_payment'] ?? null,
                            'due_date' => $item['due_date'] ?? today()->toDateString(),
                        ]);
                    }
                }
            }

            if (isset($data['categories']) && is_array($data['categories'])) {
                foreach ($data['categories'] as $item) {
                    if (! empty($item['name'])) {
                        Category::firstOrCreate([
                            'user_id' => auth()->id(),
                            'slug' => $item['slug'] ?? Str::slug($item['name'], '_'),
                        ], [
                            'name' => $item['name'],
                            'icon' => $item['icon'] ?? 'CircleHelp',
                        ]);
                    }
                }
            }
        });

        return redirect()->back()->with('success', 'Data imported successfully!');
    }
}
