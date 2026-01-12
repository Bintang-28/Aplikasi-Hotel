<?php

namespace App\Http\Controllers;

use App\Models\Review;
use App\Models\Hotel;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class ReviewController extends Controller
{
    /**
     * POST /api/hotels/{hotelId}/reviews
     * User menambah ulasan
     */
    public function store(Request $request, $hotelId)
    {
        $validator = Validator::make($request->all(), [
            'user_id' => 'required|exists:users,id',
            'rating' => 'required|integer|min:1|max:5',
            'comment' => 'nullable|string|max:500',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'error' => 'Validasi gagal',
                'errors' => $validator->errors()
            ], 422);
        }

        try {
            $hotel = Hotel::findOrFail($hotelId);

            // Cek apakah user sudah pernah review hotel ini
            $existingReview = Review::where('hotel_id', $hotelId)
                ->where('user_id', $request->user_id)
                ->first();

            if ($existingReview) {
                // Update review yang ada
                $existingReview->update([
                    'rating' => $request->rating,
                    'comment' => $request->comment,
                ]);
                $review = $existingReview;
                $message = 'Ulasan berhasil diperbarui';
            } else {
                // Buat review baru
                $review = Review::create([
                    'hotel_id' => $hotelId,
                    'user_id' => $request->user_id,
                    'rating' => $request->rating,
                    'comment' => $request->comment,
                ]);
                $message = 'Ulasan berhasil ditambahkan';
            }

            // Update average rating hotel
            $averageRating = $hotel->reviews()->avg('rating');
            $hotel->update(['rating' => round($averageRating, 1)]);

            $review->load('user');

            return response()->json([
                'success' => true,
                'message' => $message,
                'data' => $review
            ], 201);

        } catch (\Exception $e) {
            return response()->json([
                'error' => 'Gagal menambahkan ulasan',
                'message' => $e->getMessage()
            ], 500);
        }
    }

    /**
     * GET /api/hotels/{hotelId}/reviews
     * Mendapatkan semua review hotel
     */
    public function index($hotelId)
    {
        try {
            $reviews = Review::where('hotel_id', $hotelId)
                ->with('user')
                ->orderBy('created_at', 'desc')
                ->get();

            return response()->json($reviews, 200);

        } catch (\Exception $e) {
            return response()->json([
                'error' => 'Gagal memuat ulasan',
                'message' => $e->getMessage()
            ], 500);
        }
    }

    /**
     * DELETE /api/reviews/{id}
     * User menghapus reviewnya sendiri
     */
    public function destroy(Request $request, $id)
{
    try {
        $review = Review::findOrFail($id);

        // Ambil user_id dari query parameter atau body
        $userId = $request->input('user_id') ?? $request->query('user_id');

        // Cek apakah user yang menghapus adalah pemilik review
        if ($userId != $review->user_id) {
            return response()->json([
                'error' => 'Anda tidak memiliki akses untuk menghapus ulasan ini'
            ], 403);
        }

        $hotelId = $review->hotel_id;
        $review->delete();

        // Update average rating hotel
        $hotel = Hotel::find($hotelId);
        $averageRating = $hotel->reviews()->avg('rating') ?? 0;
        $hotel->update(['rating' => round($averageRating, 1)]);

        return response()->json([
            'success' => true,
            'message' => 'Ulasan berhasil dihapus'
        ], 200);

    } catch (\Exception $e) {
        return response()->json([
            'error' => 'Gagal menghapus ulasan',
            'message' => $e->getMessage()
        ], 500);
    }
}

    public function createUser(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'name' => 'required|string|max:255',
            'email' => 'required|string|email|max:255|unique:users',
            'password' => 'required|string|min:8',
            'role' => 'required|in:user,admin',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'error' => 'Validasi gagal',
                'errors' => $validator->errors()
            ], 422);
        }

        try {
            $user = User::create([
                'name' => $request->name,
                'email' => $request->email,
                'password' => Hash::make($request->password),
                'role' => $request->role,
            ]);

            return response()->json([
                'success' => true,
                'message' => 'User berhasil ditambahkan',
                'data' => $user
            ], 201);

        } catch (\Exception $e) {
            return response()->json([
                'error' => 'Gagal menambahkan user',
                'message' => $e->getMessage()
            ], 500);
        }
    }
}