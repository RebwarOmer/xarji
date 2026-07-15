<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Auth;
use LogicException;

class Expense extends Model
{
    public const CATEGORY_OPTIONS = [
        'food_drinks',
        'transportation',
        'housing',
        'bills_utilities',
        'entertainment',
        'shopping',
        'health',
        'education',
        'travel',
        'work',
        'gifts',
        'other',
    ];

    protected $fillable = ['item_name', 'amount', 'category', 'note', 'spent_on'];

    protected function casts(): array
    {
        return [
            'item_name' => 'encrypted',
            'amount' => 'encrypted',
            'note' => 'encrypted',
            'spent_on' => 'date',
        ];
    }

    protected static function booted(): void
    {
        static::addGlobalScope('owner', function (Builder $builder): void {
            $userId = Auth::id();

            $userId === null
                ? $builder->whereRaw('1 = 0')
                : $builder->where($builder->qualifyColumn('user_id'), $userId);
        });

        static::creating(function (Expense $expense): void {
            if (! Auth::check()) {
                throw new LogicException('Expenses may only be created by an authenticated user.');
            }

            $expense->user_id = Auth::id();
        });
    }
}
