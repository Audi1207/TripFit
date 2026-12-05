<?php
namespace App\Http\Controllers;

use App\Models\SavedTrip;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class SavedTripController extends Controller
{
    // Menampilkan semua perjalanan milik pengguna.
    public function index(Request $request)
    {
        $trips = $request->user()
            ->savedTrips()
            ->withCount('items')
            ->latest()
            ->get();

        return response()->json([
            'message' => 'Daftar perjalanan berhasil diambil.',
            'data' => $trips,
        ]);
    }

    // Menyimpan seluruh rekomendasi perjalanan.
    public function store(Request $request)
    {
        $validated = $request->validate([
            'trip_name' => 'required|string|max:255',
            'city_name' => 'required|string|max:255',
            'budget_level' => 'required|string|max:50',
            'duration_days' => 'required|integer|between:1,3',
            'selected_categories' => 'required|array|min:1|max:3',
            'selected_categories.*' => 'string',

            'itinerary' => 'required|array|min:1',
            'itinerary.*.day' => 'required|integer|between:1,3',
            'itinerary.*.estimated_cost_rp' => 'required|integer|min:0',
            'itinerary.*.destinations' => 'required|array',
            'itinerary.*.destinations.*.id' =>
                'required|integer|exists:destinations,id', 

            'itinerary.*.budget_limit_rp' => 'required|integer|min:0',

            'itinerary.*.destinations.*.estimated_cost_max_rp'
                => 'nullable|integer|min:0',

            'itinerary.*.destinations.*.estimated_cost_rp'
                 => 'nullable|integer|min:0',
        ]);

        $savedTrip = DB::transaction(function () use (
            $request,
            $validated
        ) {
            $totalCost = collect($validated['itinerary'])
                ->sum('estimated_cost_rp');

            $trip = $request->user()->savedTrips()->create([
                'trip_name' => $validated['trip_name'],
                'city_name' => $validated['city_name'],
                'budget_level' => $validated['budget_level'],
                'duration_days' => $validated['duration_days'],
                'selected_categories' =>
                    $validated['selected_categories'],
                'total_estimated_cost' => $totalCost,
                'daily_costs' => $validated['itinerary'],
            ]);

            foreach ($validated['itinerary'] as $day) {
                foreach ($day['destinations'] as $index => $destination) {
                    $trip->items()->create([
                        'destination_id' => $destination['id'],
                        'day_number' => $day['day'],
                        'sequence_number' => $index + 1,
                    ]);
                }
            }

            return $trip;
        });

        $savedTrip->load('items.destination.categories');

        return response()->json([
            'message' => 'Perjalanan berhasil disimpan.',
            'data' => $savedTrip,
        ], 201);
    }

    // Melihat detail satu perjalanan.
    public function show(Request $request, int $id)
{
    $trip = $request->user()
        ->savedTrips()
        ->with('items.destination.categories')
        ->findOrFail($id);

    return response()->json([
        'message' => 'Detail perjalanan berhasil diambil.',
        'data' => $trip,
    ]);
}

    // Menghapus perjalanan tersimpan.
    public function destroy(Request $request, int $id)
    {
        $trip = $request->user()
            ->savedTrips()
            ->findOrFail($id);

        $trip->delete();

        return response()->json([
            'message' => 'Perjalanan berhasil dihapus.',
        ]);
    }
}
