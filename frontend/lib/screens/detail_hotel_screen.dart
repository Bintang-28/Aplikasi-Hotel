import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'booking_screen.dart';

class DetailHotelScreen extends StatefulWidget {
  final int hotelId;
  final int availableRooms;
  final String name;
  final String loc;
  final String price;
  final String img;
  final String rating;
  final String description;
  final List<dynamic> images;
  final List<dynamic> facilities;
  final int? userId;

  const DetailHotelScreen({
    super.key,
    required this.hotelId,
    required this.name,
    required this.loc,
    required this.availableRooms,
    required this.price,
    required this.img,
    required this.rating,
    required this.description,
    this.images = const [],
    this.facilities = const [],
    this.userId,
  });

  @override
  State<DetailHotelScreen> createState() => _DetailHotelScreenState();
}

class _DetailHotelScreenState extends State<DetailHotelScreen> {
  final String baseUrl = 'https://jill-unreceding-marie.ngrok-free.dev/api';
  late PageController _pageController;
  int _currentImageIndex = 0;
  List<dynamic> reviews = [];
  int selectedRating = 0;
  final commentController = TextEditingController();
  bool isLoadingReviews = true;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _fetchReviews();
  }

  @override
  void dispose() {
    _pageController.dispose();
    commentController.dispose();
    super.dispose();
  }

  Future<void> _fetchReviews() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/hotels/${widget.hotelId}/reviews'),
        headers: {
          'Accept': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
      );

      if (response.statusCode == 200) {
        setState(() {
          reviews = jsonDecode(response.body);
          isLoadingReviews = false;
        });
      }
    } catch (e) {
      print('Error fetching reviews: $e');
      setState(() => isLoadingReviews = false);
    }
  }

  Future<void> _submitReview() async {
  if (widget.userId == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Anda harus login terlebih dahulu'), backgroundColor: Colors.red),
    );
    return;
  }

  if (selectedRating == 0) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pilih rating terlebih dahulu'), backgroundColor: Colors.red),
    );
    return;
  }

  try {
    final response = await http.post(
      Uri.parse('$baseUrl/hotels/${widget.hotelId}/reviews'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/x-www-form-urlencoded',
        'ngrok-skip-browser-warning': 'true',
      },
      body: {
        'user_id': widget.userId.toString(),
        'rating': selectedRating.toString(),
        'comment': commentController.text.trim(),
      },
    );

    if (response.statusCode == 201) {
      await _fetchReviews();
      setState(() {
        selectedRating = 0;
        commentController.clear();
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✓ Ulasan berhasil ditambahkan'), backgroundColor: Colors.green),
        );
      }
    } else {
      final error = jsonDecode(response.body);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error['message'] ?? 'Gagal menambahkan ulasan'), backgroundColor: Colors.red),
        );
      }
    }
  } catch (e) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }
}

Future<void> _deleteReview(int reviewId) async {
  if (widget.userId == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Anda harus login terlebih dahulu'), backgroundColor: Colors.red),
    );
    return;
  }

  // Konfirmasi hapus
  final confirm = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Hapus Ulasan?'),
      content: const Text('Apakah Anda yakin ingin menghapus ulasan ini?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Hapus', style: TextStyle(color: Colors.red)),
        ),
      ],
    ),
  );

  if (confirm != true) return;

  try {
    final response = await http.delete(
      Uri.parse('$baseUrl/reviews/$reviewId?user_id=${widget.userId}'),
      headers: {
        'Accept': 'application/json',
        'ngrok-skip-browser-warning': 'true',
      },
    );

    if (response.statusCode == 200) {
      await _fetchReviews();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✓ Ulasan berhasil dihapus'), backgroundColor: Colors.green),
        );
      }
    } else {
      final error = jsonDecode(response.body);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error['error'] ?? 'Gagal menghapus ulasan'), backgroundColor: Colors.red),
        );
      }
    }
  } catch (e) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image Carousel
                Stack(
                  children: [
                    SizedBox(
                      height: 300,
                      width: double.infinity,
                      child: widget.images.isNotEmpty
                          ? PageView.builder(
                              controller: _pageController,
                              onPageChanged: (index) {
                                setState(() => _currentImageIndex = index);
                              },
                              itemCount: widget.images.length,
                              itemBuilder: (context, index) {
                                return Image.network(
                                  'https://jill-unreceding-marie.ngrok-free.dev/storage/${widget.images[index]['image_path']}',
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => Container(
                                    color: Colors.grey[300],
                                    child: const Icon(Icons.broken_image, size: 80, color: Colors.grey),
                                  ),
                                );
                              },
                            )
                          : Image.network(
                              widget.img,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Container(
                                color: Colors.grey[300],
                                child: const Icon(Icons.broken_image, size: 80, color: Colors.grey),
                              ),
                            ),
                    ),
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: CircleAvatar(
                          backgroundColor: Colors.white,
                          child: IconButton(
                            icon: const Icon(Icons.arrow_back, color: Colors.black),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ),
                      ),
                    ),
                    if (widget.images.isNotEmpty)
                      Positioned(
                        bottom: 10,
                        left: 0,
                        right: 0,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            widget.images.length,
                            (index) => Container(
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _currentImageIndex == index ? Colors.white : Colors.grey,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),

                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title & Rating
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(color: Colors.blue, borderRadius: BorderRadius.circular(4)),
                            child: const Text('Hotel', style: TextStyle(color: Colors.white, fontSize: 12)),
                          ),
                          const SizedBox(width: 10),
                          const Icon(Icons.star, color: Colors.orange, size: 18),
                          Text(' ${widget.rating}/5', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                          Text(' (${reviews.length} Ulasan)', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(widget.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.location_on, color: Colors.red, size: 18),
                          const SizedBox(width: 5),
                          Expanded(child: Text(widget.loc, style: const TextStyle(color: Colors.grey))),
                        ],
                      ),
                      const Divider(height: 40),

                      // Facilities
                      const Text('Fasilitas', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 15),
                      _buildFasilitasGrid(),

                      const Divider(height: 40),

                      // Description
                      const Text('Tentang Properti', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      Text(
                        widget.description,
                        style: const TextStyle(color: Colors.black87, height: 1.5),
                      ),

                      const Divider(height: 40),

                      // Reviews Section
                      const Text('Ulasan & Rating', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 20),

// Add Review Form
Card(
  elevation: 2,
  child: Padding(
    padding: const EdgeInsets.all(16.0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Berikan Ulasan Anda', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            if (widget.userId == null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text('Login untuk review', style: TextStyle(fontSize: 11, color: Colors.orange)),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: List.generate(5, (index) {
            return GestureDetector(
              onTap: () => setState(() => selectedRating = index + 1),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Icon(
                  Icons.star,
                  color: index < selectedRating ? Colors.orange : Colors.grey[300],
                  size: 32,
                ),
              ),
            );
          }),
        ),
        if (selectedRating > 0)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Rating Anda: $selectedRating/5',
              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.orange, fontSize: 13),
            ),
          ),
        const SizedBox(height: 12),
        TextField(
          controller: commentController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Tulis komentar Anda... (opsional)',
            hintStyle: TextStyle(color: Colors.grey[400]),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: const EdgeInsets.all(12),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _submitReview,
            icon: const Icon(Icons.send, size: 18),
            label: const Text('Kirim Ulasan'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ),
      ],
    ),
  ),
),
const SizedBox(height: 20),
                      // Reviews List
                      const Text('Ulasan Terbaru', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      const SizedBox(height: 12),
                      isLoadingReviews
                          ? const Center(child: CircularProgressIndicator())
                          : reviews.isEmpty
                              ? const Center(child: Text('Belum ada ulasan'))
                              : ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: reviews.length,
                                  itemBuilder: (context, index) {
                                    final review = reviews[index];
                                    return Card(
                                      margin: const EdgeInsets.only(bottom: 12),
                                      child: Padding(
                                        padding: const EdgeInsets.all(12.0),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Text(
                                                  review['user']['name'] ?? 'Anonymous',
                                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                                ),
                                                Row(
                                                  children: List.generate(5, (i) {
                                                    return Icon(
                                                      Icons.star,
                                                      color: i < review['rating'] ? Colors.orange : Colors.grey,
                                                      size: 16,
                                                    );
                                                  }),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              review['comment'] ?? '-',
                                              style: const TextStyle(color: Colors.black87),
                                            ),
                                            const SizedBox(height: 8),
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Text(
                                                  DateTime.parse(review['created_at']).toString().split('.')[0],
                                                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                                                ),
                                                if (widget.userId == review['user_id'])
                                                  IconButton(
                                                    icon: const Icon(Icons.delete, color: Colors.red, size: 18),
                                                    onPressed: () => _deleteReview(review['id']),
                                                    constraints: const BoxConstraints(),
                                                    padding: EdgeInsets.zero,
                                                  ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.price,
                          style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.redAccent)),
                      const Text('per malam',
                          style: TextStyle(color: Colors.grey, fontSize: 12)),
                    ],
                  ),
                  // Tambahkan Column di sini untuk menumpuk teks info dan tombol
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Teks info ketersediaan jika kamar penuh
                      if (widget.availableRooms <= 0)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: Text(
                            "* Kamar tersedia besok pkl 12:00",
                            style: TextStyle(
                                color: Colors.red[700],
                                fontSize: 10,
                                fontStyle: FontStyle.italic,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ElevatedButton(
                        onPressed: widget.availableRooms > 0
                            ? () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => BookingScreen(
                                      hotelId: widget.hotelId,
                                      hotelName: widget.name,
                                      location: widget.loc,
                                      price: widget.price,
                                      image: widget.img,
                                      userId: widget.userId,
                                    ),
                                  ),
                                );
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: widget.availableRooms > 0
                              ? Colors.pinkAccent
                              : Colors.grey,
                          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        child: Text(
                          widget.availableRooms > 0 ? 'Pesan Sekarang' : 'Kamar Penuh',
                          style: const TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFasilitasGrid() {
    if (widget.facilities.isEmpty) {
      return const Text('Tidak ada fasilitas tersedia');
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 4,
      ),
      itemCount: widget.facilities.length,
      itemBuilder: (context, i) {
        final facility = widget.facilities[i];
        return Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 20),
            const SizedBox(width: 8),
            Text(facility['name'] ?? 'Fasilitas', style: const TextStyle(fontSize: 13)),
          ],
        );
      },
    );
  }
}