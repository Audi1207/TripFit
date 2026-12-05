<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('saved_trips', function (Blueprint $table) {
            $table->json('daily_costs')->nullable();
        });
    }

    public function down(): void
    {
        Schema::table('saved_trips', function (Blueprint $table) {
            $table->dropColumn('daily_costs');
        });
    }
};
