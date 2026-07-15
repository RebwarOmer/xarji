<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public $withinTransaction = false;

    public function up(): void
    {
        if (Schema::hasColumn('expenses', 'quantity')) {
            Schema::table('expenses', function (Blueprint $table): void {
                $table->dropColumn(['quantity']);
            });
        }

        if (Schema::hasColumn('expenses', 'total_price') && ! Schema::hasColumn('expenses', 'amount')) {
            Schema::table('expenses', function (Blueprint $table): void {
                $table->renameColumn('total_price', 'amount');
            });
        }

        if (! Schema::hasColumn('expenses', 'category')) {
            Schema::table('expenses', function (Blueprint $table): void {
                $table->string('category')->nullable()->after('amount');
            });
        }

        if (! Schema::hasColumn('expenses', 'note')) {
            Schema::table('expenses', function (Blueprint $table): void {
                $table->text('note')->nullable()->after('category');
            });
        }

        if (Schema::hasColumn('expenses', 'unit_price')) {
            Schema::table('expenses', function (Blueprint $table): void {
                $table->dropColumn(['unit_price']);
            });
        }

        DB::table('expenses')->whereNull('category')->update(['category' => 'other']);
    }

    public function down(): void
    {
        if (! Schema::hasColumn('expenses', 'unit_price')) {
            Schema::table('expenses', function (Blueprint $table): void {
                $table->text('unit_price')->nullable();
            });
        }

        if (Schema::hasColumn('expenses', 'category')) {
            Schema::table('expenses', function (Blueprint $table): void {
                $table->dropColumn(['category', 'note']);
            });
        }

        if (Schema::hasColumn('expenses', 'amount') && ! Schema::hasColumn('expenses', 'total_price')) {
            Schema::table('expenses', function (Blueprint $table): void {
                $table->renameColumn('amount', 'total_price');
            });
        }

        if (! Schema::hasColumn('expenses', 'quantity')) {
            Schema::table('expenses', function (Blueprint $table): void {
                $table->text('quantity')->nullable();
            });
        }
    }
};
