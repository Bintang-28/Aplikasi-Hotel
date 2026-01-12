<?php

namespace App\Http\Controllers;

use App\Models\Booking;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class BookingController extends Controller
{
    /**
     * POST /api/bookings
     * Create new booking
     */
    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'user_id' => 'required|exists:users,id',
            'hotel_id' => 'required|exists:hotels,id',
            'check_in_date' => 'required|date',
            'check_out_date' => 'required|date|after:check_in_date',
            'nights' => 'required|integer|min:1',
            'price_per_night' => 'required|integer',
            'total_price' => 'required|integer',
            'payment_method' => 'required|string',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'error' => 'Validasi gagal',
                'errors' => $validator->errors()
            ], 422);
        }

        try {
            $checkIn = $request->check_in_date;
            $checkOut = $request->check_out_date;
            $hotelId = $request->hotel_id;
    
            $hotel = Hotel::findOrFail($hotelId);
    
            // Cek ketersediaan kamar pada rentang tanggal yang dipilih
            $bookedRoomsCount = Booking::where('hotel_id', $hotelId)
                ->whereIn('status', ['success', 'pending', 'settlement', 'capture', 'dikonfirmasi'])
                ->where(function($query) use ($checkIn, $checkOut) {
                    // Logika Overlap Tanggal
                    $query->where('check_in_date', '<', $checkOut)
                          ->where('check_out_date', '>', $checkIn);
                })
                ->count();
    
            if ($bookedRoomsCount >= $hotel->total_rooms) {
                return response()->json([
                    'success' => false,
                    'message' => 'Maaf, kamar untuk tanggal tersebut sudah habis dipesan.'
                ], 422);
            }

            // Jika stok masih ada, lanjutkan proses pembuatan booking
            $booking = Booking::create($request->all());
            $booking->load('hotel');

            return response()->json([
                'success' => true,
                'message' => 'Booking berhasil dibuat',
                'data' => $booking
            ], 201);

        } catch (\Exception $e) {
            return response()->json([
                'error' => 'Gagal membuat booking',
                'message' => $e->getMessage()
            ], 500);
        }
    }

    /**
     * GET /api/bookings/{userId}
     * Get user bookings
     */
    public function getUserBookings($userId)
    {
        try {
            $bookings = Booking::where('user_id', $userId)
                ->with('hotel')
                ->orderBy('created_at', 'desc')
                ->get();

            return response()->json($bookings, 200);

        } catch (\Exception $e) {
            return response()->json([
                'error' => 'Gagal memuat booking',
                'message' => $e->getMessage()
            ], 500);
        }
    }

    /**
     * DELETE /api/bookings/{id}
     * Cancel booking
     */
    public function cancel($id)
    {
        try {
            $booking = Booking::findOrFail($id);
            $booking->update(['status' => 'cancelled']);

            return response()->json([
                'success' => true,
                'message' => 'Booking berhasil dibatalkan'
            ], 200);

        } catch (\Exception $e) {
            return response()->json([
                'error' => 'Gagal membatalkan booking',
                'message' => $e->getMessage()
            ], 500);
        }
    }

    public function getAllBookings() {
        return Booking::with(['user', 'hotel'])->orderBy('created_at', 'desc')->get();
    }

    public function updateStatusManual(Request $request, $id) {
        $booking = Booking::findOrFail($id);
        $booking->update(['status' => $request->status, 'payment_status' => 'settlement']);
        return response()->json(['message' => 'Updated']);
    }
}