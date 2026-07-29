<?php

namespace App\Models;

use App\Casts\SafeEncrypted;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Auth;
use LogicException;

class Income extends Model
{
    protected $fillable = ['source', 'amount', 'note', 'received_on'];

    protected function casts(): array
    {
        return [
            'source' => SafeEncrypted::class,
            'amount' => SafeEncrypted::class,
            'note' => SafeEncrypted::class,
            'received_on' => 'date',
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

        static::creating(function (Income $income): void {
            if (! Auth::check()) {
                throw new LogicException('Incomes may only be created by an authenticated user.');
            }

            $income->user_id = Auth::id();
        });
    }
}
