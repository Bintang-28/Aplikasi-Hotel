import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; // Tambahkan ini
import 'dart:convert'; // Tambahkan ini
import 'payment_screen.dart';

class BookingScreen extends StatefulWidget {
  final int hotelId;
  final String hotelName;
  final String location;
  final String price;
  final String image;
  final int? userId;

  const BookingScreen({
    super.key,
    required this.hotelId,
    required this.hotelName,
    required this.location,
    required this.price,
    required this.image,
    this.userId,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final String baseUrl = 'https://jill-unreceding-marie.ngrok-free.dev/api';
  DateTime? checkInDate;
  DateTime? checkOutDate;
  int nights = 0;
  
  List<DateTimeRange> bookedDateRanges = [];
  bool isLoadingDates = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchBookedDates();
    });
  }

  Future<void> _fetchBookedDates() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/hotels/${widget.hotelId}/booked-dates'),
        headers: {'ngrok-skip-browser-warning': 'true'},
      );
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        setState(() {
          bookedDateRanges = data.map((item) {
            return DateTimeRange(
              start: DateTime.parse(item['check_in_date']),
              end: DateTime.parse(item['check_out_date']),
            );
          }).toList();
          isLoadingDates = false;
        });
      }
    } catch (e) {
      print('Error fetching dates: $e');
      setState(() => isLoadingDates = false);
    }
  }

  bool _isDateBooked(DateTime date) {
    final checkDate = DateTime(date.year, date.month, date.day);

    for (var range in bookedDateRanges) {
      final start = DateTime(range.start.year, range.start.month, range.start.day);
      final end = DateTime(range.end.year, range.end.month, range.end.day);

      if ((checkDate.isAfter(start) || checkDate.isAtSameMomentAs(start)) &&
          (checkDate.isBefore(end) || checkDate.isAtSameMomentAs(end))) {
        return true;
      }
    }
    return false;
  }

  Future<void> _selectDate(BuildContext context, bool isCheckIn) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      selectableDayPredicate: (DateTime day) {
        return !_isDateBooked(day);
      },
    );
    
    if (picked != null) {
      setState(() {
        if (isCheckIn) {
          checkInDate = picked;
          if (checkOutDate != null && checkOutDate!.isBefore(checkInDate!)) {
            checkOutDate = null;
          }
        } else {
          if (checkInDate != null) {
            bool crossesBooked = false;
            for (int i = 0; i <= picked.difference(checkInDate!).inDays; i++) {
              if (_isDateBooked(checkInDate!.add(Duration(days: i)))) {
                crossesBooked = true;
                break;
              }
            }
            if (crossesBooked) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Rentang tanggal melewati tanggal yang sudah dipesan!'), backgroundColor: Colors.orange),
              );
              return;
            }
          }
          checkOutDate = picked;
        }
        
        if (checkInDate != null && checkOutDate != null) {
          nights = checkOutDate!.difference(checkInDate!).inDays;
        }
      });
    }
  }
  
  void _proceedToPayment() {
    if (widget.userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Anda harus login terlebih dahulu'), backgroundColor: Colors.red),
      );
      return;
    }

    if (checkInDate == null || checkOutDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih tanggal check-in dan check-out'), backgroundColor: Colors.red),
      );
      return;
    }

    if (nights < 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Minimal menginap 1 malam'), backgroundColor: Colors.red),
      );
      return;
    }

    final pricePerNight = int.parse(widget.price.replaceAll(RegExp(r'[^0-9]'), ''));
    final totalPrice = pricePerNight * nights;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentScreen(
          hotelId: widget.hotelId,
          hotelName: widget.hotelName,
          location: widget.location,
          image: widget.image,
          checkInDate: checkInDate!,
          checkOutDate: checkOutDate!,
          nights: nights,
          pricePerNight: pricePerNight,
          totalPrice: totalPrice,
          userId: widget.userId!,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pricePerNight = int.parse(widget.price.replaceAll(RegExp(r'[^0-9]'), ''));
    final totalPrice = pricePerNight * nights;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Hotel'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: isLoadingDates 
        ? const Center(child: CircularProgressIndicator()) 
        : SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      widget.image,
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 80,
                        height: 80,
                        color: Colors.grey[300],
                        child: const Icon(Icons.hotel),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.hotelName,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.location_on, size: 14, color: Colors.grey),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                widget.location,
                                style: const TextStyle(color: Colors.grey, fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Pilih Tanggal Menginap', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  const Text('Tanggal berwarna abu-abu sudah dipesan.', style: TextStyle(fontSize: 12, color: Colors.redAccent)),
                  const SizedBox(height: 16),
                  InkWell(
                    onTap: () => _selectDate(context, true),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today, color: Colors.blue),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Check-in', style: TextStyle(fontSize: 12, color: Colors.grey)),
                                Text(
                                  checkInDate != null 
                                      ? '${checkInDate!.day}/${checkInDate!.month}/${checkInDate!.year}'
                                      : 'Pilih tanggal',
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios, size: 16),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () => _selectDate(context, false),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today, color: Colors.blue),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Check-out', style: TextStyle(fontSize: 12, color: Colors.grey)),
                                Text(
                                  checkOutDate != null 
                                      ? '${checkOutDate!.day}/${checkOutDate!.month}/${checkOutDate!.year}'
                                      : 'Pilih tanggal',
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios, size: 16),
                        ],
                      ),
                    ),
                  ),
                  if (nights > 0) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.nights_stay, color: Colors.blue),
                          const SizedBox(width: 8),
                          Text(
                            '$nights Malam',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 16),
                  const Text('Rincian Harga', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Rp ${pricePerNight.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')} x $nights malam'),
                      Text(
                        'Rp ${totalPrice.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Divider(),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Text(
                        'Rp ${totalPrice.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
        ),
        child: ElevatedButton(
          onPressed: _proceedToPayment,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.pinkAccent,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          child: const Text('Lanjut ke Pembayaran', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
        ),
      ),
    );
  }
}