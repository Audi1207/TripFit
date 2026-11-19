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
            throw new RuntimeException('File CSV gagal dibuka.');
        }

        try {
            // 1. Membaca header CSV.
            $headers = fgetcsv($handle, 0, ',');

            if ($headers === false) {
                throw new RuntimeException('Header CSV tidak ditemukan.');
            }

            // Menghapus BOM dan spasi pada header.
            $headers[0] = preg_replace('/^\xEF\xBB\xBF/', '', $headers[0]);

            $headers = array_map('trim', $headers);

            // 2. Memastikan seluruh kolom tersedia.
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
                'review_summary',
                'data_notes',
                'data_source_status',
            ];

            foreach ($requiredHeaders as $header) {
                if (!in_array($header, $headers, true)) {
                    throw new RuntimeException(
                        "Kolom CSV tidak ditemukan: {$header}"
                    );
                }
            }

            $categories = [
                'Alam & Pegunungan',
                'Pantai & Bahari',
                'Budaya & Sejarah',
                'Kuliner',
                'Hiburan & Rekreasi',
                'Religi',
            ];

            // 3. Membaca dan memvalidasi seluruh CSV dahulu.
            $destinations = [];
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

                $id = (int) $data['destination_id'];
                $name = trim($data['destination_name']);
                $region = trim($data['region_name']);
                $province = trim($data['province']);
                $category = trim($data['category']);

                if (
                    $id <= 0 ||
                    $name === '' ||
                    $region === '' ||
                    $province === ''
                ) {
                    throw new RuntimeException(
                        "Data wajib tidak lengkap pada baris {$lineNumber}."
                    );
                }

                if (isset($seenIds[$id])) {
                    throw new RuntimeException(
                        "ID destinasi duplikat: {$id}"
                    );
                }

                $seenIds[$id] = true;

                if (!in_array($category, $categories, true)) {
                    throw new RuntimeException(
                        "Kategori tidak valid: {$category}"
                    );
                }

                $ticketPrice = trim($data['ticket_price_rp']) !== ''
                    ? (int) $data['ticket_price_rp']
                    : 0;

                $rating = trim($data['rating']) !== ''
                    ? (float) $data['rating']
                    : null;

                $foodPriceMin = trim($data['main_food_price_min_rp']) !== ''
                    ? (int) $data['main_food_price_min_rp']
                    : null;

                $foodPriceMax = trim($data['main_food_price_max_rp']) !== ''
                    ? (int) $data['main_food_price_max_rp']
                    : null;

                if ($category === 'Kuliner') {
                    if (
                        $foodPriceMin === null ||
                        $foodPriceMax === null ||
                        $foodPriceMin > $foodPriceMax
                    ) {
                        throw new RuntimeException(
                            "Rentang harga makanan tidak valid: {$name}"
                        );
                    }
                }

                $data['_id'] = $id;
                $data['_name'] = $name;
                $data['_region'] = $region;
                $data['_province'] = $province;
                $data['_category'] = $category;
                $data['_ticket_price'] = $ticketPrice;
                $data['_rating'] = $rating;
                $data['_food_min'] = $foodPriceMin;
                $data['_food_max'] = $foodPriceMax;

                $destinations[] = $data;
            }

            if (count($destinations) !== 86) {
                throw new RuntimeException(
                    'Jumlah destinasi CSV harus tepat 86. Ditemukan: '
                    . count($destinations)
                );
            }

            // 4. Menyimpan data dalam satu transaksi.
            DB::transaction(function () use ($destinations, $categories) {

                // Menghapus enam destinasi kuliner lama.
                DB::table('destinations')
                    ->whereIn('id', [51, 52, 53, 54, 55, 56])
                    ->delete();

                // Membuat master kategori.
                foreach ($categories as $categoryName) {
                    DB::table('categories')->updateOrInsert(
                        ['category_name' => $categoryName],
                        ['updated_at' => now()]
                    );
                }

                $processed = 0;

                foreach ($destinations as $data) {

                    // 5. Mengambil atau membuat wilayah.
                    $city = DB::table('cities')
                        ->where('city_name', $data['_region'])
                        ->where('province', $data['_province'])
                        ->first();

                    if (!$city) {
                        $cityId = DB::table('cities')->insertGetId([
                            'city_name' => $data['_region'],
                            'province' => $data['_province'],
                            'created_at' => now(),
                            'updated_at' => now(),
                        ]);
                    } else {
                        $cityId = $city->id;
                    }

                    // 6. Menentukan data destinasi.
                    $destinationData = [
                        'city_id' => $cityId,
                        'destination_name' => $data['_name'],
                        'administrative_city_regency' =>
                            trim($data['administrative_city_regency']),
                        'ticket_price_rp' => $data['_ticket_price'],
                        'rating' => $data['_rating'],
                        'main_food_price_min_rp' => $data['_food_min'],
                        'main_food_price_max_rp' => $data['_food_max'],
                        'updated_at' => now(),
                    ];

                    // Kolom tambahan hanya diperbarui jika CSV berisi nilai.
                    $optionalColumns = [
                        'address',
                        'food_specialty',
                        'google_review_count',
                        'review_summary',
                        'data_notes',
                        'data_source_status',
                    ];

                    foreach ($optionalColumns as $column) {
                        $value = trim((string) ($data[$column] ?? ''));

                        if ($value !== '') {
                            $destinationData[$column] = $column ===
                                'google_review_count'
                                ? (int) $value
                                : $value;
                        }
                    }

                    // 7. Update atau insert berdasarkan ID.
                    $existing = DB::table('destinations')
                        ->where('id', $data['_id'])
                        ->first();

                    if ($existing) {
                        DB::table('destinations')
                            ->where('id', $data['_id'])
                            ->update($destinationData);
                    } else {
                        $destinationData['id'] = $data['_id'];
                        $destinationData['created_at'] = now();

                        DB::table('destinations')
                            ->insert($destinationData);
                    }

                    // 8. Memperbarui relasi kategori.
                    $categoryId = DB::table('categories')
                        ->where('category_name', $data['_category'])
                        ->value('id');

                    if (!$categoryId) {
                        throw new RuntimeException(
                            "Kategori tidak ditemukan: {$data['_category']}"
                        );
                    }

                    DB::table('destination_categories')
                        ->where('destination_id', $data['_id'])
                        ->delete();

                    DB::table('destination_categories')->insert([
                        'destination_id' => $data['_id'],
                        'category_id' => $categoryId,
                        'created_at' => now(),
                        'updated_at' => now(),
                    ]);

                    $processed++;
                }

                $this->command->info(
                    "Total destinasi berhasil diproses: {$processed}"
                );
            });

            $this->command->info(
                'DestinationSeeder berhasil dijalankan!'
            );

        } finally {
            fclose($handle);
        }
    }
}
