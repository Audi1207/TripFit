<?php
namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\File;
use RuntimeException;

class DestinationSeeder extends Seeder
{
    public function run(): void
    {
        $filePath = database_path('seeders/data/destinations.csv');

        if (!File::exists($filePath)) {
            throw new RuntimeException(
                'File destinations.csv tidak ditemukan.'
            );
        }

        $handle = fopen($filePath, 'r');

        if ($handle === false) {
            throw new RuntimeException('CSV gagal dibuka.');
        }

        try {
            // 1. Membaca header CSV.
            $headers = fgetcsv($handle, 0, ',');

            if ($headers === false) {
                throw new RuntimeException('Header CSV tidak ditemukan.');
            }

            $headers[0] = preg_replace('/^\xEF\xBB\xBF/', '', $headers[0]);
            $headers = array_map('trim', $headers);

            $requiredHeaders = [
                'destination_id',
                'destination_name',
                'region_name',
                'province',
                'administrative_city_regency',
                'category',
                'ticket_price_rp',
                'rating',
                'main_food_price_min_rp',
                'main_food_price_max_rp',
                'address',
                'food_specialty',
                'google_review_count',
                'latitude',
                'longitude',
            ];

            foreach ($requiredHeaders as $header) {
                if (!in_array($header, $headers, true)) {
                    throw new RuntimeException(
                        "Kolom CSV tidak ditemukan: {$header}"
                    );
                }
            }

            $validCategories = [
                'Alam & Pegunungan',
                'Pantai & Bahari',
                'Budaya & Sejarah',
                'Kuliner',
                'Hiburan & Rekreasi',
                'Religi',
            ];

            // 2. Membaca dan memvalidasi seluruh data CSV.
            $destinations = [];
            $seenNames = [];
            $seenIds = [];
            $lineNumber = 1;

            while (($row = fgetcsv($handle, 0, ',')) !== false) {
                $lineNumber++;

                if ($row === [null] || $row === []) {
                    continue;
                }

                if (count($row) !== count($headers)) {
                    throw new RuntimeException(
                        "Jumlah kolom tidak sesuai pada baris {$lineNumber}."
                    );
                }

                $data = array_combine($headers, $row);

                $csvId = trim($data['destination_id']);
                $name = trim($data['destination_name']);
                $region = trim($data['region_name']);
                $category = trim($data['category']);

                if (
                    !ctype_digit($csvId) ||
                    (int) $csvId <= 0 ||
                    $name === '' ||
                    $region === ''
                ) {
                    throw new RuntimeException(
                        "Data wajib tidak valid pada baris {$lineNumber}."
                    );
                }

                $nameKey = mb_strtolower($name);

                if (isset($seenNames[$nameKey])) {
                    throw new RuntimeException(
                        "Nama destinasi duplikat: {$name}"
                    );
                }

                if (isset($seenIds[$csvId])) {
                    throw new RuntimeException(
                        "ID CSV duplikat: {$csvId}"
                    );
                }

                $seenNames[$nameKey] = true;
                $seenIds[$csvId] = true;

                if (!in_array($category, $validCategories, true)) {
                    throw new RuntimeException(
                        "Kategori tidak valid: {$category}"
                    );
                }

                if (
                    !is_numeric($data['ticket_price_rp']) ||
                    (int) $data['ticket_price_rp'] < 0
                ) {
                    throw new RuntimeException(
                        "Harga tiket tidak valid: {$name}"
                    );
                }

                if (
                    trim($data['rating']) !== '' &&
                    !is_numeric($data['rating'])
                ) {
                    throw new RuntimeException(
                        "Rating tidak valid: {$name}"
                    );
                }

                if ($category === 'Kuliner') {
                    if (
                        !is_numeric($data['main_food_price_min_rp']) ||
                        !is_numeric($data['main_food_price_max_rp']) ||
                        (int) $data['main_food_price_min_rp'] < 0 ||
                        (int) $data['main_food_price_min_rp'] >
                            (int) $data['main_food_price_max_rp']
                    ) {
                        throw new RuntimeException(
                            "Harga makanan tidak valid: {$name}"
                        );
                    }

                    if ((int) $data['ticket_price_rp'] !== 0) {
                        throw new RuntimeException(
                            "Destinasi Kuliner harus memiliki tiket Rp0: {$name}"
                        );
                    }
                }

                foreach (['latitude', 'longitude'] as $coordinate) {
                    if (
                        trim($data[$coordinate]) !== '' &&
                        !is_numeric($data[$coordinate])
                    ) {
                        throw new RuntimeException(
                            "Koordinat {$coordinate} tidak valid: {$name}"
                        );
                    }
                }

                if (
                    trim($data['google_review_count']) !== '' &&
                    (
                        !ctype_digit(trim($data['google_review_count']))
                    )
                ) {
                    throw new RuntimeException(
                        "Google review count tidak valid: {$name}"
                    );
                }

                $data['_name'] = $name;
                $data['_name_key'] = $nameKey;
                $data['_region'] = $region;
                $data['_category'] = $category;

                $destinations[] = $data;
            }

            if (count($destinations) !== 128) {
                throw new RuntimeException(
                    'CSV harus berisi 128 destinasi. Ditemukan: '
                    . count($destinations)
                );
            }

            // 3. Sinkronisasi database dalam satu transaksi.
            DB::transaction(function () use (
                $destinations,
                $validCategories
            ) {
                // Mengambil destinasi lama berdasarkan nama.
                $existingRows = DB::table('destinations')
                    ->select('id', 'destination_name')
                    ->get();

                $existingByName = [];

                foreach ($existingRows as $existing) {
                    $key = mb_strtolower(
                        trim($existing->destination_name)
                    );

                    if (isset($existingByName[$key])) {
                        throw new RuntimeException(
                            "Nama destinasi lama duplikat: {$existing->destination_name}"
                        );
                    }

                    $existingByName[$key] = $existing->id;
                }

                // Memastikan jumlah perubahan sesuai hasil audit.
                $matchedCount = 0;
                $newCount = 0;

                foreach ($destinations as $data) {
                    if (isset($existingByName[$data['_name_key']])) {
                        $matchedCount++;
                    } else {
                        $newCount++;
                    }
                }

                $obsoleteCount = count($existingRows) - $matchedCount;

                if (
                    $matchedCount !== 125 ||
                    $newCount !== 3 ||
                    $obsoleteCount !== 9
                ) {
                    throw new RuntimeException(
                        "Audit gagal. Ditemukan: {$matchedCount} lama, "
                        . "{$newCount} baru, {$obsoleteCount} dihapus. "
                        . "Database tidak diubah."
                    );
                }

                // Membuat master kategori.
                foreach ($validCategories as $categoryName) {
                    DB::table('categories')->updateOrInsert(
                        ['category_name' => $categoryName],
                        ['updated_at' => now()]
                    );
                }

                $categoryIds = DB::table('categories')
                    ->whereIn('category_name', $validCategories)
                    ->pluck('id', 'category_name');

                $keptIds = [];
                $updatedCount = 0;
                $insertedCount = 0;

                // 4. Memproses seluruh destinasi.
                foreach ($destinations as $data) {
                    $city = DB::table('cities')
                        ->where('city_name', $data['_region'])
                        ->first();

                    if (!$city) {
                        throw new RuntimeException(
                            "Wilayah tidak ditemukan: {$data['_region']}"
                        );
                    }

                    $categoryId = $categoryIds->get(
                        $data['_category']
                    );

                    if (!$categoryId) {
                        throw new RuntimeException(
                            "Kategori tidak ditemukan: {$data['_category']}"
                        );
                    }

                    // Semua kolom yang tersedia di CSV diperbarui.
                    $destinationData = [
                        'city_id' => $city->id,
                        'destination_name' => $data['_name'],
                        'administrative_city_regency' =>
                            trim($data['administrative_city_regency']),
                        'ticket_price_rp' =>
                            (int) $data['ticket_price_rp'],
                        'rating' => trim($data['rating']) !== ''
                            ? (float) $data['rating']
                            : null,
                        'main_food_price_min_rp' =>
                            trim($data['main_food_price_min_rp']) !== ''
                                ? (int) $data['main_food_price_min_rp']
                                : null,
                        'main_food_price_max_rp' =>
                            trim($data['main_food_price_max_rp']) !== ''
                                ? (int) $data['main_food_price_max_rp']
                                : null,
                        'address' => trim($data['address']) !== ''
                            ? trim($data['address'])
                            : null,
                        'food_specialty' =>
                            trim($data['food_specialty']) !== ''
                                ? trim($data['food_specialty'])
                                : null,
                        'google_review_count' =>
                            trim($data['google_review_count']) !== ''
                                ? (int) $data['google_review_count']
                                : null,
                        'latitude' => trim($data['latitude']) !== ''
                            ? (float) $data['latitude']
                            : null,
                        'longitude' => trim($data['longitude']) !== ''
                            ? (float) $data['longitude']
                            : null,
                        'updated_at' => now(),
                    ];

                    // Mencari ID database lama berdasarkan nama.
                    $existingId = $existingByName[$data['_name_key']]
                        ?? null;

                    if ($existingId !== null) {
                        DB::table('destinations')
                            ->where('id', $existingId)
                            ->update($destinationData);

                        $destinationId = $existingId;
                        $updatedCount++;
                    } else {
                        // ID baru dibuat otomatis oleh MySQL.
                        $destinationData['created_at'] = now();

                        $destinationId = DB::table('destinations')
                            ->insertGetId($destinationData);

                        $insertedCount++;
                    }

                    $keptIds[] = $destinationId;

                    // Sinkronisasi relasi kategori.
                    DB::table('destination_categories')
                        ->where('destination_id', $destinationId)
                        ->delete();

                    DB::table('destination_categories')->insert([
                        'destination_id' => $destinationId,
                        'category_id' => $categoryId,
                        'created_at' => now(),
                        'updated_at' => now(),
                    ]);
                }

                // 5. Menghapus destinasi yang tidak ada di CSV.
                $obsoleteIds = DB::table('destinations')
                    ->whereNotIn('id', $keptIds)
                    ->pluck('id')
                    ->all();

                // Melindungi riwayat rekomendasi jika ada referensi.
                if (
                    count($obsoleteIds) > 0 &&
                    DB::table('recommendation_items')
                        ->whereIn('destination_id', $obsoleteIds)
                        ->exists()
                ) {
                    throw new RuntimeException(
                        'Penghapusan dibatalkan karena masih ada '
                        . 'riwayat rekomendasi yang memakai destinasi lama.'
                    );
                }

                if (count($obsoleteIds) > 0) {
                    DB::table('destinations')
                        ->whereIn('id', $obsoleteIds)
                        ->delete();
                }

                $this->command->info(
                    "Destinasi lama diperbarui: {$updatedCount}"
                );

                $this->command->info(
                    "Destinasi baru ditambahkan: {$insertedCount}"
                );

                $this->command->info(
                    "Destinasi lama dihapus: " . count($obsoleteIds)
                );
            });

            $this->command->info(
                'Sinkronisasi 128 destinasi berhasil!'
            );

        } finally {
            fclose($handle);
        }
    }
}
