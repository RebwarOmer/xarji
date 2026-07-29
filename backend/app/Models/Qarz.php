<?php

namespace App\Models;

use App\Casts\SafeEncrypted;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Auth;
use LogicException;

class Qarz extends Model
{
    protected $fillable = [
        'type',
        'title',
        'total_amount',
        'remaining_balance',
        'monthly_payment',
        'due_date',
    ];

    protected function casts(): array
    {
        return [
            'title' => SafeEncrypted::class,
            'total_amount' => SafeEncrypted::class,
            'remaining_balance' => SafeEncrypted::class,
            'monthly_payment' => SafeEncrypted::class,
            'due_date' => 'date',
        ];
    }

    protected function setDueDateAttribute($value): void
    {
        $this->attributes['due_date'] = \Illuminate\Support\Carbon::parse($value)->format('Y-m-d');
    }

    protected static function booted(): void
    {
        static::addGlobalScope('owner', function (Builder $builder): void {
            $userId = Auth::id();

            $userId === null
                ? $builder->whereRaw('1 = 0')
                : $builder->where($builder->qualifyColumn('user_id'), $userId);
        });

        static::creating(function (Qarz $qarz): void {
            if (! Auth::check()) {
                throw new LogicException('Qarz items may only be created by an authenticated user.');
            }

            $qarz->user_id = Auth::id();
        });
    }
}
