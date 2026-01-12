<?php

use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return response()->json([
        'message' => 'DimBi Hotel API',
        'version' => '1.0',
        'status' => 'active'
    ]);
});