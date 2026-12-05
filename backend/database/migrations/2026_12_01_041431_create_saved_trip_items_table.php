
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('saved_trip_items', function (Blueprint $table) {
            $table->id();

            $table->foreignId('saved_trip_id')
                ->constrained('saved_trips')
                ->cascadeOnDelete();

            $table->foreignId('destination_id')
                ->constrained('destinations')
                ->cascadeOnDelete();

            $table->unsignedTinyInteger('day_number');
            $table->unsignedSmallInteger('sequence_number')->default(1);

            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('saved_trip_items');
    }
};
