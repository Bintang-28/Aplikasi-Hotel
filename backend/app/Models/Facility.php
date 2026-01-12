<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Facility extends Model
{
    protected $fillable = ['hotel_id', 'name', 'icon'];

    public function hotel()
    {
        return $this->belongsTo(Hotel::class);
    }
}