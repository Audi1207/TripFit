<?php
namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class SavedTripItem extends Model
{
    protected $fillable = [
        'saved_trip_id',
        'destination_id',
        'day_number',
        'sequence_number',
    ];

    protected $casts = [
        'day_number' => 'integer',
        'sequence_number' => 'integer',
    ];

    public function savedTrip(): BelongsTo
    {
        return $this->belongsTo(SavedTrip::class);
    }

    public function destination(): BelongsTo
    {
        return $this->belongsTo(Destination::class);
    }
}
