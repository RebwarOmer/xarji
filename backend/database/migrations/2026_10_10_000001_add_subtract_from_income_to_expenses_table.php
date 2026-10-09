<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public $withinTransaction = false;

    public function up(): void
    {
        if (! Schema::hasColumn('expenses', 'subtract_from_income')) {
            Schema::table('expenses', function (Blueprint $table): void {
                $table->boolean('subtract_from_income')->default(true)->after('amount');
            });
        }
    }

    public function down(): void
    {
        if (Schema::hasColumn('expenses', 'subtract_from_income')) {
            Schema::table('expenses', function (Blueprint $table): void {
                $table->dropColumn('subtract_from_income');
            });
        }
    }
};

