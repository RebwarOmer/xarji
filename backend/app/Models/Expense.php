<?php

namespace App\Models;

use App\Casts\SafeEncrypted;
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

    protected $fillable = ['item_name', 'amount', 'category', 'note', 'spent_on', 'subtract_from_income'];

    protected function casts(): array
    {
        return [
            'item_name' => SafeEncrypted::class,
            'amount' => SafeEncrypted::class,
            'note' => SafeEncrypted::class,
            'spent_on' => 'date',
            'subtract_from_income' => 'boolean',
        ];
    }

    protected function setSpentOnAttribute($value): void
    {
        $this->attributes['spent_on'] = \Illuminate\Support\Carbon::parse($value)->format('Y-m-d');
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
