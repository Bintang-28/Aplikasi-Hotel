<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Hotel extends Model
{
    protected $fillable = [
        'name',
        'location',
        'rating',
        'price',
        'total_rooms',
        'image',
        'description'
    ];

    protected $casts = [
        'price' => 'integer',
        'rating' => 'decimal:1',
    ];

    public function facilities()
    {
        return $this->hasMany(Facility::class);
    }

    public function images()
    {
        return $this->hasMany(HotelImage::class)->orderBy('order');
    }

    public function reviews()
    {
        return $this->hasMany(Review::class)->with('user');
    }

    // Hitung rata-rata rating dari reviews
    public function averageRating()
    {
        return $this->reviews()->avg('rating') ?? 0;
    }
}