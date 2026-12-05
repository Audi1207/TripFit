<?php
namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class SavedTrip extends Model
{
    protected $fillable = [
        'user_id',
        'trip_name',
        'city_name',
        'budget_level',
        'duration_days',
        'selected_categories',
        'total_estimated_cost',
        'daily_costs',
    ];

    protected $casts = [
    'selected_categories' => 'array',
    'daily_costs' => 'array',
    'duration_days' => 'integer',
    'total_estimated_cost' => 'integer',
];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function items(): HasMany
    {
        return $this->hasMany(SavedTripItem::class);
    }
}
