<?php

namespace App\Http\Controllers;

use App\Models\Booking;
use Illuminate\Http\Request;
use Exception;
use Illuminate\Support\Facades\Log;

class TransactionController extends Controller
{
    public function create(Request $request)
{
    try {
        $validated = $request->validate([
            'user_id' => 'required|integer',
            'hotel_id' => 'required|integer',
            'check_in_date' => 'required|date',
            'check_out_date' => 'required|date',
            'nights' => 'required|integer',
            'price_per_night' => 'required|integer',
            'total_price' => 'required|integer',
            'payment_method' => 'required|string',
            'guest_name' => 'required|string',
            'guest_email' => 'required|email',
        ]);

        // CEK PESANAN DOUBLE: Cari apakah ada booking pending untuk user, hotel, dan tanggal yang sama
        $existingBooking = Booking::where('user_id', $validated['user_id'])
            ->where('hotel_id', $validated['hotel_id'])
            ->where('check_in_date', $validated['check_in_date'])
            ->where('status', 'pending')
            ->first();

        if ($existingBooking) {
            $booking = $existingBooking;
            $orderId = $booking->order_id; // Gunakan Order ID lama
        } else {
            $orderId = 'BOOK-' . time() . '-' . rand(1000, 9999);
            $booking = Booking::create([
                'user_id' => $validated['user_id'],
                'hotel_id' => $validated['hotel_id'],
                'check_in_date' => $validated['check_in_date'],
                'check_out_date' => $validated['check_out_date'],
                'nights' => $validated['nights'],
                'price_per_night' => $validated['price_per_night'],
                'total_price' => $validated['total_price'],
                'payment_method' => $validated['payment_method'],
                'payment_status' => 'pending',
                'order_id' => $orderId,
                'status' => 'pending',
            ]);
        }

        $serverKey = env('MIDTRANS_SERVER_KEY');
        $payload = [
            'transaction_details' => [
                'order_id' => $orderId,
                'gross_amount' => (int) $validated['total_price'],
            ],
            'customer_details' => [
                'first_name' => $validated['guest_name'],
                'email' => $validated['guest_email'],
            ],
        ];

        $curl = curl_init();
        curl_setopt_array($curl, [
            CURLOPT_URL => 'https://app.sandbox.midtrans.com/snap/v1/transactions',
            CURLOPT_RETURNTRANSFER => true,
            CURLOPT_CUSTOMREQUEST => 'POST',
            CURLOPT_POSTFIELDS => json_encode($payload),
            CURLOPT_HTTPHEADER => [
                'Content-Type: application/json',
                'Authorization: Basic ' . base64_encode($serverKey . ':'),
            ],
        ]);

        $response = curl_exec($curl);
        $result = json_decode($response, true);
        curl_close($curl);

        if (isset($result['token'])) {
            return response()->json([
                'success' => true,
                'booking_id' => $booking->id,
                'snap_token' => $result['token'],
            ], 201);
        }
        return response()->json(['success' => false, 'error' => $result], 400);

    } catch (Exception $e) {
        return response()->json(['success' => false, 'error' => $e->getMessage()], 400);
    }
}

    public function checkStatus($bookingId)
    {
        try {
            $booking = Booking::findOrFail($bookingId);
            return response()->json([
                'booking_id' => $booking->id,
                'payment_status' => $booking->payment_status,
                'status' => $booking->status,
                'order_id' => $booking->order_id,
                'total_price' => $booking->total_price,
            ], 200);
        } catch (Exception $e) {
            return response()->json(['error' => 'Booking not found'], 404);
        }
    }

    public function notification(Request $request)
    {
        try {
            $notification = $request->all();
            $serverKey = env('MIDTRANS_SERVER_KEY');
            $orderId = $notification['order_id'];
            $statusCode = $notification['status_code'];
            $grossAmount = $notification['gross_amount'];

            // Verifikasi Signature agar database bisa terupdate secara otomatis
            $localSignature = hash("sha512", $orderId . $statusCode . $grossAmount . $serverKey);

            if ($notification['signature_key'] !== $localSignature) {
                return response()->json(['message' => 'Invalid signature'], 403);
            }

            $booking = Booking::where('order_id', $orderId)->first();

            if ($booking) {
                $transactionStatus = $notification['transaction_status'];
                
                // Jika pembayaran sukses, ubah status agar centang hijau muncul di Flutter
                if ($transactionStatus == 'settlement' || $transactionStatus == 'capture') {
                    $booking->update([
                        'payment_status' => 'settlement',
                        'status' => 'success' // Status ini yang akan memicu stok berkurang
                    ]);
                } else if ($transactionStatus == 'pending') {
                    $booking->update([
                        'payment_status' => 'pending',
                        'status' => 'pending'
                    ]);
                } else {
                    $booking->update([
                        'payment_status' => $transactionStatus,
                        'status' => 'cancelled'
                    ]);
                }
            }

            return response()->json(['message' => 'OK'], 200);

        } catch (\Exception $e) {
            return response()->json(['error' => $e->getMessage()], 400);
        }
    }
}