<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\HotelController;
use App\Http\Controllers\ReviewController;
use App\Http\Controllers\Auth\LoginController;
use App\Http\Controllers\BookingController;
use App\Http\Controllers\TransactionController;


// Auth Routes
Route::post('/login', [LoginController::class, 'login']);
Route::post('/register', [LoginController::class, 'register']);
Route::get('/user/{id}', [LoginController::class, 'getProfile']);
Route::post('/user/{id}/update', [LoginController::class, 'updateProfile']);

// User Management Routes (Admin)
Route::prefix('admin')->group(function () {
    Route::get('/users', [LoginController::class, 'getAllUsers']);
    Route::post('/users', [LoginController::class, 'createUser']);
    Route::put('/users/{id}', [LoginController::class, 'updateUser']);
    Route::delete('/users/{id}', [LoginController::class, 'deleteUser']);

    // Hotel Management Routes (Admin)
    Route::post('/hotels', [HotelController::class, 'store']);
    Route::put('/hotels/{id}', [HotelController::class, 'update']);
    Route::delete('/hotels/{id}', [HotelController::class, 'destroy']);
});

// Booking Routes
Route::post('/bookings', [BookingController::class, 'store']);
Route::get('/bookings/{userId}', [BookingController::class, 'getUserBookings']);
Route::delete('/bookings/{id}', [BookingController::class, 'cancel']);
Route::get('/bookings/{id}/status', [BookingController::class, 'checkStatus']);

Route::get('/bookings/{id}/status', [TransactionController::class, 'checkStatus']);
Route::get('/hotels/{id}/booked-dates', [HotelController::class, 'getBookedDates']);

Route::post('/transactions', [TransactionController::class, 'create']);
Route::post('/midtrans/notification', [TransactionController::class, 'notification']);

Route::get('/payment/finish', function() {
    return response()->json(['message' => 'Pembayaran Berhasil! Silakan kembali ke aplikasi.']);
});

// Public Hotel Routes
Route::get('/hotels', [HotelController::class, 'index']);
Route::get('/hotels/{id}', [HotelController::class, 'show']);

// Review Routes
Route::post('/hotels/{hotelId}/reviews', [ReviewController::class, 'store']);
Route::get('/hotels/{hotelId}/reviews', [ReviewController::class, 'index']);
Route::delete('/reviews/{id}', [ReviewController::class, 'destroy']);