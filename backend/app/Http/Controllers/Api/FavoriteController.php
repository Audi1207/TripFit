<?php
namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Favorite;
use App\Models\Destination;
use Illuminate\Http\Request;

class FavoriteController extends Controller
{
    // Menampilkan semua favorite milik user yang login
    public function index(Request $request)
    {
        $favorites = Favorite::with('destination')
            ->where('user_id', $request->user()->id)
            ->latest()
            ->get();

        return response()->json([
            'success' => true,
            'data' => $favorites,
        ]);
    }

    // Menambahkan destinasi ke favorite
    public function store(Request $request)
    {
        $validated = $request->validate([
            'destination_id' => ['required', 'exists:destinations,id'],
        ]);

        $favorite = Favorite::firstOrCreate([
            'user_id' => $request->user()->id,
            'destination_id' => $validated['destination_id'],
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Destinasi berhasil disimpan ke favorite.',
            'data' => $favorite->load('destination'),
        ], 201);
    }

    // Menghapus destinasi dari favorite
    public function destroy(Request $request, $destinationId)
    {
        $favorite = Favorite::where('user_id', $request->user()->id)
            ->where('destination_id', $destinationId)
            ->first();

        if (!$favorite) {
            return response()->json([
                'success' => false,
                'message' => 'Favorite tidak ditemukan.',
            ], 404);
        }

        $favorite->delete();

        return response()->json([
            'success' => true,
            'message' => 'Favorite berhasil dihapus.',
        ]);
    }
}
