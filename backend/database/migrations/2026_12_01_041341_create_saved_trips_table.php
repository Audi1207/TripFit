
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('saved_trips', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();

            $table->string('trip_name');
            $table->string('city_name');
            $table->string('budget_level');
            $table->unsignedTinyInteger('duration_days');
            $table->json('selected_categories')->nullable();

            $table->unsignedBigInteger('total_estimated_cost')->default(0);

            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('saved_trips');
    }
};
