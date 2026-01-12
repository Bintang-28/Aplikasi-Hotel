<?php

namespace Database\Seeders;

use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;
use App\Models\User;
use Illuminate\Support\Facades\Hash;

class adminuserseeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        User::create([
            'name' => 'Bintang',
            'email' => 'Bintang@gmail.com',
            'password' => Hash::make('12345678'),
            'role' => 'admin',        
        ]);

        User::create([
            'name' => 'Raya',
            'email' => 'Shafaraya@gmail.com',
            'password' => Hash::make('12345678'),
            'role' => 'user',        
        ]);
    }
}