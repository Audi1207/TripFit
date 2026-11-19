
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('destinations', function (Blueprint $table) {
            $table->string('food_specialty', 255)->nullable();
            $table->unsignedInteger('google_review_count')->nullable();
            $table->text('review_summary')->nullable();
            $table->text('data_notes')->nullable();
            $table->string('data_source_status', 100)->nullable();
        });
    }

    public function down(): void
    {
        Schema::table('destinations', function (Blueprint $table) {
            $table->dropColumn([
                'food_specialty',
                'google_review_count',
                'review_summary',
                'data_notes',
                'data_source_status',
            ]);
        });
    }
};
