<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Hotel;

class HotelSeeder extends Seeder
{
    public function run(): void
    {
        $hotels = [
            [
                'name' => 'Grand Serenity Resort',
                'location' => 'Kuta, Bali',
                'rating' => 4.8,
                'price' => 1850000,
                'image' => 'https://images.unsplash.com/photo-1571003123894-1f0594d2b5d9?w=500',
                'description' => 'Resort mewah dengan pemandangan pantai yang menakjubkan.'
            ],
            [
                'name' => 'The Skyline Heritage',
                'location' => 'Sudirman, Jakarta',
                'rating' => 4.9,
                'price' => 2100000,
                'image' => 'https://images.unsplash.com/photo-1542314831-068cd1dbfeeb?w=500',
                'description' => 'Hotel bisnis di jantung kota Jakarta dengan fasilitas lengkap.'
            ],
            [
                'name' => 'Pine Forest Villa',
                'location' => 'Lembang, Bandung',
                'rating' => 4.7,
                'price' => 950000,
                'image' => 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=500',
                'description' => 'Villa sejuk di pegunungan dengan suasana alam yang asri.'
            ],
        ];

        foreach ($hotels as $hotel) {
            Hotel::create($hotel);
        }
    }
}