<?php

use App\Http\Controllers\Api\RecommendationController;
use App\Http\Controllers\Api\CityController;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\DestinationController;
use App\Http\Controllers\Api\FavoriteController;
use App\Http\Controllers\SavedTripController;

// Public routes (tanpa login)
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']); 

// Public City Routes
Route::get('/cities', [CityController::class, 'index']);
Route::get('/cities/{id}', [CityController::class, 'show']); 

Route::get('/destinations', [DestinationController::class, 'index']);
Route::get('/destinations/{id}', [DestinationController::class, 'show']); 

// Recommendation Route
Route::post('/recommendations', [RecommendationController::class, 'recommend']);

// Protected routes (wajib login)
Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/profile', [AuthController::class, 'profile']);  

// Saved Trips
Route::get('/saved-trips', [SavedTripController::class, 'index']);

Route::post('/saved-trips', [SavedTripController::class, 'store']);

Route::get('/saved-trips/{id}', [SavedTripController::class, 'show']);

Route::delete('/saved-trips/{id}', [SavedTripController::class, 'destroy']);

// Favorite Routes
Route::get('/favorites', [FavoriteController::class, 'index']);
Route::post('/favorites', [FavoriteController::class, 'store']);
Route::delete('/favorites/{destinationId}', [FavoriteController::class, 'destroy']);

    // Endpoint bawaan Laravel, tetap dipertahankan
    Route::get('/user', function (Request $request) {
        return $request->user();
    });
});
