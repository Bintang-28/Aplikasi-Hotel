<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Booking extends Model
{
    protected $fillable = [
        'user_id',
        'hotel_id',
        'check_in_date',
        'check_out_date',
        'nights',
        'price_per_night',
        'total_price',
        'payment_method',
        'payment_status',
        'status',
        'order_id',
    ];

    protected $casts = [
        'check_in_date' => 'date',
        'check_out_date' => 'date',
        'price_per_night' => 'integer',
        'total_price' => 'integer',
        'nights' => 'integer',
    ];

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function hotel()
    {
        return $this->belongsTo(Hotel::class);
    }

    public function scopeByPaymentStatus($query, $status)
    {
        return $query->where('payment_status', $status);
    }

    public function updatePaymentStatus($transactionStatus, $fraudStatus = null)
    {
        if ($transactionStatus == 'capture' || $transactionStatus == 'settlement') {
            if ($fraudStatus !== 'challenge') {
                $this->payment_status = 'settlement'; // Status yang dicari Flutter untuk centang hijau
                $this->status = 'success'; // Status pengurang stok
            }
        } else if ($transactionStatus == 'pending') {
            $this->payment_status = 'pending';
            $this->status = 'pending';
        } else {
            $this->payment_status = $transactionStatus;
            $this->status = 'cancelled';
        }
        
        $this->save();
    }
}