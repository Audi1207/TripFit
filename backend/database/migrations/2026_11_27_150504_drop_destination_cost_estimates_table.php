
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::dropIfExists('destination_cost_estimates');
    }

    public function down(): void
    {
        // Tabel lama tidak dibuat ulang karena sudah tidak digunakan.
    }
};
