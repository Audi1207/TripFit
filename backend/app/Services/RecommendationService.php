<?php
namespace App\Services;

use App\Models\Destination;
use Illuminate\Support\Collection;
use InvalidArgumentException;

class RecommendationService
{
    private function getAllCategories(): array
    {
        return [
            'Alam & Pegunungan',
            'Pantai & Bahari',
            'Budaya & Sejarah',
            'Kuliner',
            'Hiburan & Rekreasi',
            'Religi',
        ];
    }

    private function getBudgetConfiguration(string $budgetLevel): array
    {
        $budgets = [
            'hemat' => [
                'min' => 70000,
                'max' => 130000,
            ],
            'standar' => [
                'min' => 130000,
                'max' => 180000,
            ],
            'fleksibel' => [
                'min' => 180000,
                'max' => 250000,
            ],
        ];

        if (!isset($budgets[$budgetLevel])) {
            throw new InvalidArgumentException(
                'Pilihan budget tidak valid.'
            );
        }

        return $budgets[$budgetLevel];
    }

    private function encodeCategories(array $categoryNames): array
    {
        $encoded = [];

        foreach ($this->getAllCategories() as $category) {
            $encoded[] = in_array(
                $category,
                $categoryNames,
                true
            ) ? 1 : 0;
        }

        return $encoded;
    }

    private function calculateEuclideanDistance(
        array $userVector,
        array $destinationVector
    ): float {
        if (count($userVector) !== count($destinationVector)) {
            throw new InvalidArgumentException(
                'Jumlah fitur kedua vektor harus sama.'
            );
        }

        $sum = 0;

        foreach ($userVector as $index => $value) {
            $difference = $value - $destinationVector[$index];
            $sum += pow($difference, 2);
        }

        return sqrt($sum);
    }

    
/**
 * Menghitung biaya destinasi.
 *
 * Biaya makanan hanya dihitung jika pengguna
 * memilih kategori Kuliner.
 *
 * Destinasi kuliner yang menjadi alternatif
 * tanpa pilihan Kuliner tidak dikenakan biaya makanan.
 */
private function calculateDestinationCost(
    $destination,
    array $selectedCategories
): ?array {
    $categories = $destination->categories
        ->pluck('category_name')
        ->all();

    $isCulinary = in_array('Kuliner', $categories, true);
    $userSelectedCulinary = in_array(
        'Kuliner',
        $selectedCategories,
        true
    );

    if ($isCulinary && $userSelectedCulinary) {
        $minimum = $destination->main_food_price_min_rp;
        $maximum = $destination->main_food_price_max_rp;

        if ($minimum === null || $maximum === null) {
            return null;
        }

        return [
            'min' => (int) $minimum,
            'max' => (int) $maximum,
            'type' => 'Kuliner',
        ];
    }

    $ticketPrice = (int) $destination->ticket_price_rp;

    return [
        'min' => $ticketPrice,
        'max' => $ticketPrice,
        'type' => 'Tiket Wisata',
    ];
}


    /**
     * Memberikan skor kemiripan dan informasi biaya.
     */
    private function rankDestinations(
        Collection $destinations,
        array $selectedCategories
    ): Collection {
        $userVector = $this->encodeCategories(
            $selectedCategories
        );

        return $destinations->map(function ($destination) use (
            $userVector,
            $selectedCategories
        ) {
            $destinationCategories = $destination
                ->categories
                ->pluck('category_name')
                ->all();

            $destinationVector = $this->encodeCategories(
                $destinationCategories
            );

            $distance = $this->calculateEuclideanDistance(
                $userVector,
                $destinationVector
            );

            $cost = $this->calculateDestinationCost(
                $destination,
                $selectedCategories
            );

            if ($cost === null) {
                return null;
            }

            $hasMatchingCategory = !empty(
                array_intersect(
                    $selectedCategories,
                    $destinationCategories
                )
            );

            $destination->distance = round($distance, 5);

            $destination->similarity_score = round(
                1 / (1 + $distance),
                5
            );

            $destination->estimated_cost_min_rp = $cost['min'];
            $destination->estimated_cost_max_rp = $cost['max'];
            $destination->cost_type = $cost['type'];

            $destination->is_alternative = !$hasMatchingCategory;

            $destination->recommendation_type = $hasMatchingCategory
                ? 'Rekomendasi Utama'
                : 'Alternatif Kategori';

            return $destination;
        })->filter()->sort(function ($a, $b) {
            $distanceComparison =
                $a->distance <=> $b->distance;

            if ($distanceComparison !== 0) {
                return $distanceComparison;
            }

            $ratingComparison = (float) ($b->rating ?? 0)
                <=> (float) ($a->rating ?? 0);

            if ($ratingComparison !== 0) {
                return $ratingComparison;
            }

            // Jika relevansi dan rating sama, prioritaskan biaya lebih rendah.
            return (int) $a->estimated_cost_max_rp
                <=> (int) $b->estimated_cost_max_rp;
        })->values();
    }

    
private function buildItinerary(
    Collection $destinations,
    int $durationDays,
    int $dailyBudget,
    Collection $fallbackDestinations,
    array $selectedCategories
): array {
    $remainingDestinations = $destinations->values();
    $remainingFallbackDestinations = $fallbackDestinations->values();
    $itinerary = [];

    $hasCulinaryPreference = in_array(
        'Kuliner',
        $selectedCategories,
        true
    );

    for ($day = 1; $day <= $durationDays; $day++) {
        $remainingDays = $durationDays - $day + 1;

        // Sebarkan kandidat utama ke seluruh hari.
        $maxDestinationsForDay = (int) ceil(
            $remainingDestinations->count() / $remainingDays
        );

        if ($hasCulinaryPreference) {
            $maxDestinationsForDay = max(2, $maxDestinationsForDay);
        }

        $selectedForDay = [];
        $dailyCost = 0;

        // Pilih destinasi berdasarkan kondisi dan sisa budget.
        $pickDestination = function (
            Collection &$pool,
            callable $condition
        ) use (&$selectedForDay, &$dailyCost, $dailyBudget): bool {
            foreach ($pool as $index => $destination) {
                if (!$condition($destination)) {
                    continue;
                }

                $cost = (int) $destination->estimated_cost_max_rp;

                if ($dailyCost + $cost > $dailyBudget) {
                    continue;
                }

                $selectedForDay[] = $destination;
                $dailyCost += $cost;
                $pool->forget($index);

                return true;
            }

            return false;
        };

        if ($hasCulinaryPreference) {
            // Prioritaskan satu destinasi kuliner.
            $pickDestination(
                $remainingDestinations,
                fn ($destination) => $destination->categories
                    ->contains('category_name', 'Kuliner')
            );

            // Pasangkan dengan wisata non-kuliner dari rekomendasi utama.
            $hasTourism = $pickDestination(
                $remainingDestinations,
                fn ($destination) => !$destination->categories
                    ->contains('category_name', 'Kuliner')
            );

            // Jika wisata utama tidak tersedia/terjangkau,
            // gunakan alternatif non-kuliner sebagai pendamping.
            if (!$hasTourism) {
                $pickDestination(
                    $remainingFallbackDestinations,
                    fn ($destination) => !$destination->categories
                        ->contains('category_name', 'Kuliner')
                );
            }
        }

        // Isi slot tersisa dengan rekomendasi utama yang masih muat budget.
        while (
            count($selectedForDay) < $maxDestinationsForDay &&
            $remainingDestinations->isNotEmpty()
        ) {
            $picked = $pickDestination(
                $remainingDestinations,
                fn ($destination) => true
            );

            if (!$picked) {
                break;
            }
        }

        // Alternatif umum digunakan setelah rekomendasi utama habis.
        while (
            count($selectedForDay) < $maxDestinationsForDay &&
            $remainingDestinations->isEmpty() &&
            $remainingFallbackDestinations->isNotEmpty()
        ) {
            $picked = $pickDestination(
                $remainingFallbackDestinations,
                fn ($destination) => true
            );

            if (!$picked) {
                break;
            }
        }

        $itinerary[] = [
            'day' => $day,
            'budget_limit_rp' => $dailyBudget,
            'estimated_cost_rp' => $dailyCost,
            'remaining_budget_rp' => $dailyBudget - $dailyCost,
            'destinations' => array_map(
                fn ($destination) => $destination->toArray(),
                $selectedForDay
            ),
        ];
    }

    return $itinerary;
}


    /**
     * Proses utama rekomendasi TripFit.
     */
    public function getRecommendations(
        string $regionName,
        array $selectedCategories,
        string $budgetLevel,
        int $durationDays,
        int $resultCount = 5
    ): array {

        $selectedCategories = array_values(
            array_unique($selectedCategories)
        );

        if (empty(trim($regionName))) {
            throw new InvalidArgumentException(
                'Wilayah harus dipilih.'
            );
        }

        if (
            empty($selectedCategories) ||
            count($selectedCategories) > 3
        ) {
            throw new InvalidArgumentException(
                'Pilih minimal 1 dan maksimal 3 kategori.'
            );
        }

        if (array_diff(
            $selectedCategories,
            $this->getAllCategories()
        )) {
            throw new InvalidArgumentException(
                'Kategori yang dipilih tidak valid.'
            );
        }

        if (!in_array($durationDays, [1, 2, 3], true)) {
            throw new InvalidArgumentException(
                'Durasi perjalanan harus 1, 2, atau 3 hari.'
            );
        }

        if ($resultCount < 1 || $resultCount > 5) {
            throw new InvalidArgumentException(
                'Jumlah alternatif harus antara 1 sampai 5.'
            );
        }

        // 1. Menentukan batas budget harian.
        $budget = $this->getBudgetConfiguration(
            $budgetLevel
        );

        $dailyBudget = $budget['max'];

        $totalBudget = $dailyBudget * $durationDays;

        // 2. Mengambil semua destinasi dari kota pilihan.
        // Mendukung nama kota yang memiliki tambahan wilayah,
        // misalnya Malang dan Malang Raya.
        $destinations = Destination::with([
            'city',
            'categories',
        ])
            ->whereHas('city', function ($query) use ($regionName) {
                $query->where('city_name', $regionName)
                    ->orWhere(
                        'city_name',
                        'LIKE',
                        trim($regionName) . ' %'
                    );
            })
            ->get();

        // 3. Menghitung kemiripan kategori.
        $rankedDestinations = $this->rankDestinations(
            $destinations,
            $selectedCategories
        );

        // 4. Memisahkan rekomendasi utama dan alternatif kategori.
        $primaryCandidates = $rankedDestinations
            ->filter(fn ($destination) =>
                !$destination->is_alternative
            );

        $categoryAlternatives = $rankedDestinations
            ->filter(fn ($destination) =>
                $destination->is_alternative
            );

        // 5. Rekomendasi utama yang masih sesuai budget harian.
        $primaryWithinBudget = $primaryCandidates
            ->filter(fn ($destination) =>
                $destination->estimated_cost_max_rp
                <= $dailyBudget
            )
            ->values();

        // 6. Alternatif kategori yang masih sesuai budget.
        $categoryWithinBudget = $categoryAlternatives
            ->filter(fn ($destination) =>
                $destination->estimated_cost_max_rp
                <= $dailyBudget
            )
            ->take($resultCount)
            ->values();

        // 7. Alternatif budget: kategori sesuai,
        // tetapi biaya destinasi melebihi budget harian.
        $budgetAlternatives = $primaryCandidates
            ->filter(fn ($destination) =>
                $destination->estimated_cost_max_rp
                > $dailyBudget
            )
            ->map(function ($destination) use ($dailyBudget) {
                $destination->recommendation_type =
                    'Alternatif Budget';

                $destination->budget_excess_rp =
                    $destination->estimated_cost_max_rp
                    - $dailyBudget;

                return $destination;
            })
            ->take($resultCount)
            ->values();

        
        // 8. Kandidat itinerary hanya dari rekomendasi utama.
            $itineraryCandidates = $primaryWithinBudget
                ->values();


        // 9. Menyusun itinerary harian.
        $itinerary = $this->buildItinerary(
    $itineraryCandidates,
    $durationDays,
    $dailyBudget,
    $categoryWithinBudget,
    $selectedCategories
);

        // 10. Ringkasan hasil rekomendasi.
        return [
            'city_name' => $regionName,

            'budget_summary' => [
                'budget_level' => $budgetLevel,
                'daily_budget_min_rp' => $budget['min'],
                'daily_budget_max_rp' => $dailyBudget,
                'duration_days' => $durationDays,
                'total_budget_max_rp' => $totalBudget,
                'currency' => 'IDR',
            ],

            'itinerary' => $itinerary,

            'recommendation_summary' => [
                'primary_count' => $primaryWithinBudget->count(),
                'category_alternative_count' =>
                    $categoryWithinBudget->count(),
                'budget_alternative_count' =>
                    $budgetAlternatives->count(),
            ],

            'category_alternatives' =>
                $categoryWithinBudget->values(),

            'budget_alternatives' =>
                $budgetAlternatives->values(),
        ];
    }
}