<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Auth;
use LogicException;

class Category extends Model
{
    protected $fillable = ['user_id', 'name', 'slug', 'icon'];

    protected static function booted(): void
    {
        static::addGlobalScope('owner', function (Builder $builder): void {
            $userId = Auth::id();

            $userId === null
                ? $builder->whereRaw('1 = 0')
                : $builder->where($builder->qualifyColumn('user_id'), $userId);
        });

        static::creating(function (Category $category): void {
            if (! Auth::check()) {
                throw new LogicException('Categories may only be created by an authenticated user.');
            }

            $category->user_id = Auth::id();
        });
    }
}
