<?php

namespace App\Http\Controllers;

use App\Models\Hotel;
use App\Models\Facility;
use App\Models\HotelImage;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Storage;

class HotelController extends Controller
{
    /**
     * GET /api/hotels
     */
    public function index()
    {
        try {
            $hotels = Hotel::with(['facilities', 'images', 'reviews'])
                ->orderBy('created_at', 'asc') 
                ->get();
            
            $hotels->each(function ($hotel) {
                $hotel->average_rating = $hotel->averageRating();
                
                $today = now()->format('Y-m-d');

                $occupiedCount = \App\Models\Booking::where('hotel_id', $hotel->id)
                    ->whereIn('status', ['success', 'pending', 'settlement', 'capture', 'confirmed'])
                    ->where(function ($query) use ($today) {
                        $query->where('check_in_date', '<=', $today)
                            ->where('check_out_date', '>', $today);
                    })
                    ->count();

                // Jika total_rooms = 1 dan occupiedCount = 1, maka available_rooms jadi 0
                $hotel->available_rooms = max(0, $hotel->total_rooms - $occupiedCount);
            });
            
            return response()->json($hotels, 200);
        } catch (\Exception $e) {
            return response()->json(['error' => $e->getMessage()], 500);
        }
    }

    /**
     * GET /api/hotels/{id}
     */
    public function show($id)
    {
        try {
            $hotel = Hotel::with(['facilities', 'images', 'reviews.user'])
                ->findOrFail($id);
            
            $hotel->average_rating = $hotel->averageRating();
            $hotel->review_count = $hotel->reviews->count();
            
            return response()->json($hotel, 200);
            
        } catch (\Exception $e) {
            return response()->json([
                'error' => 'Hotel tidak ditemukan',
                'message' => $e->getMessage()
            ], 404);
        }
    }

    /**
     * POST /api/admin/hotels
     */
    public function store(Request $request)
    {
        Log::info('Store hotel request', [
            'fields' => $request->except('images'),
            'has_images' => $request->hasFile('images'),
            'image_count' => count($request->file('images') ?? []),
        ]);

        $validator = Validator::make($request->all(), [
            'name' => 'required|string|max:255',
            'location' => 'required|string|max:255',
            'price' => 'required|numeric|min:0',
            'total_rooms' => 'required|integer|min:1',
            'description' => 'required|string|min:10',
            'images' => 'required|array|min:1',
            'images.*' => 'required|image|mimes:jpeg,png,jpg,gif|max:5120',
            'facilities' => 'nullable|array',
            'facilities.*' => 'nullable|string',
        ]);

        if ($validator->fails()) {
            Log::error('Validation failed', ['errors' => $validator->errors()]);
            return response()->json([
                'error' => 'Validasi gagal',
                'errors' => $validator->errors()
            ], 422);
        }

        try {
            $hotel = Hotel::create([
                'name' => trim($request->name),
                'location' => trim($request->location),
                'rating' => 0,
                'price' => (int) $request->price,
                'total_rooms' => (int) $request->total_rooms,
                'image' => '',
                'description' => trim($request->description),
            ]);

            // Save images
            if ($request->hasFile('images')) {
                foreach ($request->file('images') as $index => $imageFile) {
                    $imagePath = $this->saveImageFile($imageFile, $hotel->id);
                    
                    HotelImage::create([
                        'hotel_id' => $hotel->id,
                        'image_path' => $imagePath,
                        'is_primary' => $index === 0,
                        'order' => $index,
                    ]);

                    if ($index === 0) {
                        $hotel->update(['image' => $imagePath]);
                    }
                }
            }

            // Save facilities
            if ($request->has('facilities') && is_array($request->facilities)) {
                foreach ($request->facilities as $facilityName) {
                    if (!empty($facilityName)) {
                        Facility::create([
                            'hotel_id' => $hotel->id,
                            'name' => $facilityName,
                            'icon' => $this->getFacilityIcon($facilityName),
                        ]);
                    }
                }
            }

            $hotel->load(['facilities', 'images']);

            return response()->json([
                'success' => true,
                'message' => 'Hotel berhasil ditambahkan',
                'data' => $hotel
            ], 201);
            
        } catch (\Exception $e) {
            Log::error('Error creating hotel', ['error' => $e->getMessage()]);
            return response()->json([
                'error' => 'Gagal menambahkan hotel',
                'message' => $e->getMessage()
            ], 500);
        }
    }

    /**
     * PUT /api/admin/hotels/{id}
     */
    public function update(Request $request, $id)
    {
        Log::info('Update hotel request', ['id' => $id, 'data' => $request->all()]);

        $validator = Validator::make($request->all(), [
            'name' => 'sometimes|string|max:255',
            'location' => 'sometimes|string|max:255',
            'price' => 'sometimes|integer|min:0',
            'total_rooms' => 'sometimes|integer|min:1',
            'description' => 'sometimes|string|min:10',
            'images' => 'sometimes|array',
            'images.*' => 'sometimes|image|mimes:jpeg,png,jpg,gif|max:5120',
            'facilities' => 'sometimes|array',
            'facilities.*' => 'sometimes|string',
        ]);

        if ($validator->fails()) {
            Log::error('Validation error', ['errors' => $validator->errors()]);
            return response()->json([
                'error' => 'Validasi gagal',
                'errors' => $validator->errors()
            ], 422);
        }

        try {
            $hotel = Hotel::findOrFail($id);
            
            // Update basic fields if provided
            $updateData = $request->only(['name', 'location', 'price', 'total_rooms', 'description']);
            if (!empty($updateData)) {
                $hotel->update($updateData);
            }

            // Handle images - only if new ones are uploaded
            if ($request->hasFile('images')) {
                // Delete old images from storage
                foreach ($hotel->images as $oldImage) {
                    Storage::disk('public')->delete($oldImage->image_path);
                    $oldImage->delete();
                }

                // Save new images
                foreach ($request->file('images') as $index => $imageFile) {
                    $imagePath = $this->saveImageFile($imageFile, $hotel->id);
                    
                    HotelImage::create([
                        'hotel_id' => $hotel->id,
                        'image_path' => $imagePath,
                        'is_primary' => $index === 0,
                        'order' => $index,
                    ]);

                    if ($index === 0) {
                        $hotel->update(['image' => $imagePath]);
                    }
                }
            }

            // Handle facilities - only if provided
            if ($request->has('facilities') && is_array($request->facilities)) {
                // Delete old facilities
                $hotel->facilities()->delete();

                // Save new facilities
                foreach ($request->facilities as $facilityName) {
                    if (!empty($facilityName)) {
                        Facility::create([
                            'hotel_id' => $hotel->id,
                            'name' => $facilityName,
                            'icon' => $this->getFacilityIcon($facilityName),
                        ]);
                    }
                }
            }

            $hotel->load(['facilities', 'images']);

            return response()->json([
                'success' => true,
                'message' => 'Hotel berhasil diperbarui',
                'data' => $hotel
            ], 200);
            
        } catch (\Exception $e) {
            Log::error('Error updating hotel', ['error' => $e->getMessage()]);
            return response()->json([
                'error' => 'Gagal memperbarui hotel',
                'message' => $e->getMessage()
            ], 500);
        }
    }

    /**
     * DELETE /api/admin/hotels/{id}
     */
    public function destroy($id)
    {
        try {
            $hotel = Hotel::findOrFail($id);
            
            // Delete images from storage
            foreach ($hotel->images as $image) {
                Storage::disk('public')->delete($image->image_path);
            }
            
            // Delete hotel (cascade delete will handle facilities, images, reviews)
            $hotel->delete();

            return response()->json([
                'success' => true,
                'message' => 'Hotel berhasil dihapus'
            ], 200);
            
        } catch (\Exception $e) {
            Log::error('Error deleting hotel', ['error' => $e->getMessage()]);
            return response()->json([
                'error' => 'Gagal menghapus hotel',
                'message' => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Helper: Save image file
     */
    private function saveImageFile($imageFile, $hotelId)
    {
        $fileName = 'hotel_' . $hotelId . '_' . time() . '_' . rand(1000, 9999) . '.' . $imageFile->getClientOriginalExtension();
        $path = 'hotels/' . $fileName;

        Storage::disk('public')->put($path, file_get_contents($imageFile));

        return $path;
    }

    /**
     * Helper: Get icon for facility
     */
    private function getFacilityIcon($facilityName)
    {
        $icons = [
            'wifi' => 'wifi',
            'ac' => 'ac_unit',
            'parkir' => 'local_parking',
            'kolam renang' => 'pool',
            'restoran' => 'restaurant',
            'gym' => 'fitness_center',
            'spa' => 'spa',
            'laundry' => 'local_laundry_service',
        ];

        $lower = strtolower($facilityName);
        foreach ($icons as $key => $icon) {
            if (str_contains($lower, $key)) {
                return $icon;
            }
        }

        return 'check_circle';
    }

    public function getBookedDates($id)
    {
        try {
            // Ambil semua booking yang statusnya dianggap 'sudah terbayar/aman'
            // Tambahkan 'pending' jika Anda ingin memblokir tanggal saat orang baru mau bayar
            $bookedDates = \App\Models\Booking::where('hotel_id', $id)
                ->whereIn('status', ['success', 'dikonfirmasi', 'settlement', 'capture', 'pending'])
                ->get(['check_in_date', 'check_out_date']);

            $formattedDates = $bookedDates->map(function ($booking) {
                return [
                    // Pastikan format Carbon Y-m-d agar sinkron dengan DateTime Flutter
                    'check_in_date' => \Carbon\Carbon::parse($booking->check_in_date)->format('Y-m-d'),
                    'check_out_date' => \Carbon\Carbon::parse($booking->check_out_date)->format('Y-m-d'),
                ];
            });

            return response()->json($formattedDates, 200);

        } catch (\Exception $e) {
            return response()->json([], 500);
        }
    }
}