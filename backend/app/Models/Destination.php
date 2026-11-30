<?php
namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Destination extends Model
{
    protected $fillable = [
        'city_id',
        'destination_name',
        'description',
        'address',
        'latitude',
        'longitude',
        'image_url',
        'administrative_city_regency',
        'ticket_price_rp',
        'main_food_price_min_rp',
        'main_food_price_max_rp',
        'rating',
        'food_specialty',
        'google_review_count',
        'review_summary',
        'data_notes',
        'data_source_status',
    ];

    protected $casts = [
        'ticket_price_rp' => 'integer',
        'main_food_price_min_rp' => 'integer',
        'main_food_price_max_rp' => 'integer',
        'rating' => 'decimal:1',
        'google_review_count' => 'integer',
    ];

    public function city(): BelongsTo
    {
        return $this->belongsTo(City::class);
    }

    public function categories(): BelongsToMany
    {
        return $this->belongsToMany(
            Category::class,
            'destination_categories'
        )->withTimestamps();
    }


    public function recommendationItems(): HasMany
    {
        return $this->hasMany(RecommendationItem::class);
    }
}