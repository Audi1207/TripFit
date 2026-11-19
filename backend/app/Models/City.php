<?php
namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class City extends Model
{
    protected $fillable = [
        'city_name',
        'province',
        'image_url',
    ];

    public function destinations(): HasMany
    {
        return $this->hasMany(Destination::class);
    }

    public function recommendationHistories(): HasMany
    {
        return $this->hasMany(RecommendationHistory::class);
    }
}
