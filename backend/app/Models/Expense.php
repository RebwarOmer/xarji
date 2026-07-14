<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Auth;
use LogicException;

class Expense extends Model
{
    protected $fillable = ['item_name', 'quantity', 'unit_price', 'total_price', 'spent_on'];

    protected function casts(): array
    {
        return [
            'item_name' => 'encrypted',
            'quantity' => 'encrypted',
            'unit_price' => 'encrypted',
            'total_price' => 'encrypted',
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
