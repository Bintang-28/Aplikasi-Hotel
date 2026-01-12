import 'package:flutter/material.dart';
import 'package:frontend/screens/my_bookings_screen.dart';
import 'package:frontend/screens/profile_screen.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'login_screen.dart';
import 'admin_panel_screen.dart'; 
import 'detail_hotel_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  final String role;

  const HomeScreen({super.key, this.role = 'user'});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final String baseUrl = 'https://jill-unreceding-marie.ngrok-free.dev/api';
  List<dynamic> hotels = [];
  List<dynamic> filteredHotels = [];
  Map<String, dynamic>? currentUserData;
  bool isLoading = true;
  int? currentUserId;

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUserId();
    fetchHotels();
    _fetchUserProfile(); // TAMBAHKAN INI: Panggil saat initState
  }

  Future<void> _loadUserId() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        currentUserId = prefs.getInt('user_id');
      });
    }
  }

  Future<void> fetchHotels() async {
    if (!mounted) return;
    setState(() => isLoading = true);
    
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/hotels'),
        headers: {
          'Accept': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
      );

      if (response.statusCode == 200) {
        if (mounted) {
          setState(() {
            hotels = jsonDecode(response.body);
            filteredHotels = hotels;
            isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() => isLoading = false);
        }
        print('Error: ${response.statusCode}');
      }
    } catch (e) {
      if (mounted) {
        setState(() => isLoading = false);
      }
      print('Error fetching hotels: $e');
    }
  }

  Future<void> _fetchUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('user_id');
    
    if (userId != null) {
      try {
        final response = await http.get(
          Uri.parse('$baseUrl/user/$userId'),
          headers: {
            'Accept': 'application/json',
            'ngrok-skip-browser-warning': 'true'
          },
        );

        if (response.statusCode == 200) {
          if (mounted) {
            setState(() {
              currentUserData = jsonDecode(response.body);
            });
          }
        }
      } catch (e) {
        print('Error fetching profile: $e');
      }
    }
  }

  void _runFilter(String enteredKeyword) {
    List<dynamic> results = [];
    if (enteredKeyword.isEmpty) {
      // Jika kolom pencarian kosong, tampilkan semua hotel
      results = hotels;
    } else {
      // Cari berdasarkan nama hotel atau lokasi
      results = hotels.where((hotel) =>
          hotel['name'].toLowerCase().contains(enteredKeyword.toLowerCase()) ||
          hotel['location'].toLowerCase().contains(enteredKeyword.toLowerCase())
      ).toList();
    }

    setState(() {
      filteredHotels = results;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 120.0,
            floating: true,
            pinned: true,
            elevation: 0,
            backgroundColor: Colors.blueAccent,
            title: Row(
              children: [
                Container(
                  width: 45,
                  height: 45,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      )
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/logo.png',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.white,
                          child: const Icon(Icons.hotel, color: Colors.blueAccent),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'DimBi Hotel', 
                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ],
            ),
            actions: [
              _buildProfileDropdown(context),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(80),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: _buildSearchBar(),
              ),
            ),
          ),

          // 2. Konten Utama
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('Kategori Populer'),
                  const SizedBox(height: 12),
                  _buildCategories(),
                  
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle('Rekomendasi Untukmu'),
                          const SizedBox(height: 4),
                          Text(
                            widget.role == 'admin' ? 'Mode Admin Aktif' : 'Temukan penawaran terbaik hari ini', 
                            style: TextStyle(color: Colors.grey[600], fontSize: 14)
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.refresh, color: Colors.blueAccent),
                        onPressed: fetchHotels,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // 3. Horizontal Promo Banner
          SliverToBoxAdapter(
            child: _buildPromoBanner(),
          ),

          // 4. Daftar Hotel dari API
          if (isLoading)
            const SliverToBoxAdapter(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(40.0),
                  child: CircularProgressIndicator(),
                ),
              ),
            )
          else if (filteredHotels.isEmpty)
            SliverToBoxAdapter(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(40.0),
                  child: Column(
                    children: [
                      Icon(Icons.search_off, size: 80, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        'Hotel tidak ditemukan',
                        style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                      ),
                      if (widget.role == 'admin') ...[
                        const SizedBox(height: 8),
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(builder: (context) => const AdminPanelScreen()),
                            );
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('Tambah Hotel'),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final hotel = filteredHotels[index];
                    return _buildHotelCard(context, hotel);
                  },
                  childCount: filteredHotels.length,
                ),
              ),
            ),
          
          const SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),
      
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // --- WIDGET HELPER ---

  Widget _buildProfileDropdown(BuildContext context) {
    // Pastikan URL storage sesuai dengan backend Anda
    final String storageUrl = 'https://jill-unreceding-marie.ngrok-free.dev/storage/';

    return PopupMenuButton<String>(
      // Gunakan child bukan icon untuk menghindari penumpukan
      offset: const Offset(0, 50),
      onSelected: (value) {
        if (value == 'profile') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ProfileScreen()),
          ).then((_) {
            // PENTING: Panggil kembali fetch agar logo profil terupdate setelah diedit
            _fetchUserProfile();
          });
        } else if (value == 'admin') {
          Navigator.pushReplacement(
            context, 
            MaterialPageRoute(builder: (context) => const AdminPanelScreen())
          );
        } else if (value == 'logout') {
          Navigator.pushAndRemoveUntil(
            context, 
            MaterialPageRoute(builder: (context) => const LoginScreen()), 
            (r) => false
          );
        }
      },
      itemBuilder: (context) => [
        // Info singkat di paling atas dropdown
        PopupMenuItem(
          enabled: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                currentUserData?['name'] ?? 'User',
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
              ),
              const Divider(),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'profile', 
          child: ListTile(
            leading: Icon(Icons.person_outline), 
            title: Text('Profil Saya'),
            contentPadding: EdgeInsets.zero,
          )
        ),
        if (widget.role == 'admin')
          const PopupMenuItem(
            value: 'admin', 
            child: ListTile(
              leading: Icon(Icons.admin_panel_settings_outlined, color: Colors.orange), 
              title: Text('Admin Panel'),
              contentPadding: EdgeInsets.zero,
            )
          ),
        const PopupMenuDivider(),
        const PopupMenuItem(
          value: 'logout', 
          child: ListTile(
            leading: Icon(Icons.logout, color: Colors.red), 
            title: Text('Keluar'),
            contentPadding: EdgeInsets.zero,
          )
        ),
      ],
      // Gunakan child bukan icon untuk menghindari penumpukan
      child: Container(
        width: 40,
        height: 40,
        margin: const EdgeInsets.only(right: 8),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 6,
              offset: const Offset(0, 2),
            )
          ],
        ),
        child: ClipOval(
          child: (currentUserData != null && currentUserData!['profile_photo'] != null)
              ? Image.network(
                  storageUrl + currentUserData!['profile_photo'],
                  fit: BoxFit.cover,
                  // Jika gambar gagal dimuat dari server
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: Colors.white,
                    child: const Icon(
                      Icons.account_circle,
                      color: Colors.blueAccent,
                      size: 35,
                    ),
                  ),
                )
              : Container(
                  color: Colors.white,
                  child: const Icon(
                    Icons.account_circle,
                    color: Colors.blueAccent,
                    size: 35,
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))],
      ),
      child: TextField(
        controller: _searchController, // Hubungkan controller
        onChanged: (value) => _runFilter(value), // Panggil filter saat diketik
        decoration: InputDecoration(
          hintText: 'Cari hotel, kota, atau area...',
          prefixIcon: const Icon(Icons.search, color: Colors.blueAccent),
          suffixIcon: _searchController.text.isNotEmpty 
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _runFilter('');
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87));
  }

  Widget _buildCategories() {
    final categories = [
      {'name': 'Dekat Saya', 'icon': Icons.near_me},
      {'name': 'Pantai', 'icon': Icons.beach_access},
      {'name': 'Kota', 'icon': Icons.apartment},
      {'name': 'Gunung', 'icon': Icons.terrain},
    ];
    return SizedBox(
      height: 90,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, i) => Padding(
          padding: const EdgeInsets.only(right: 20),
          child: Column(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: Colors.blueAccent.withOpacity(0.1),
                child: Icon(categories[i]['icon'] as IconData, color: Colors.blueAccent),
              ),
              const SizedBox(height: 8),
              Text(categories[i]['name'] as String, style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPromoBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      height: 150,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(colors: [Colors.blueAccent, Colors.lightBlue]),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20, bottom: -20,
            child: Icon(Icons.celebration, size: 150, color: Colors.white.withOpacity(0.2)),
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Promo Akhir Tahun!', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                const Text('Diskon hingga 45% untuk hotel pilihan', style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.blueAccent),
                  child: const Text('Klaim Kupon'),
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildHotelCard(BuildContext context, dynamic hotel) {
    final priceFormatted = 'Rp ${hotel['price'].toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), 
      (Match m) => '${m[1]}.'
    )}';

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailHotelScreen(
              hotelId: hotel['id'],
              name: hotel['name'],
              loc: hotel['location'],
              price: priceFormatted,
              img: 'https://jill-unreceding-marie.ngrok-free.dev/storage/${hotel['image']}',
              rating: hotel['rating']?.toString() ?? '0',
              description: hotel['description'],
              images: hotel['images'] ?? [],
              facilities: hotel['facilities'] ?? [],
              userId: currentUserId,
              availableRooms: hotel['available_rooms'] ?? 0,
            ),
          ),
        ).then((_) => fetchHotels());
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: Image.network(
                'https://jill-unreceding-marie.ngrok-free.dev/storage/${hotel['image']}',
                height: 180, 
                width: double.infinity, 
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  height: 180,
                  color: Colors.grey[300],
                  child: const Center(child: Icon(Icons.broken_image, size: 50, color: Colors.grey)),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          hotel['name'], 
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.orange, size: 18),
                          Text(
                            hotel['rating']?.toString() ?? '0', 
                            style: const TextStyle(fontWeight: FontWeight.bold)
                          ),
                        ],
                      )
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.grey, size: 14),
                      Expanded(
                        child: Text(
                          hotel['location'], 
                          style: const TextStyle(color: Colors.grey, fontSize: 13),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        hotel['available_rooms'] > 0 ? Icons.event_available : Icons.event_busy,
                        size: 14,
                        color: hotel['available_rooms'] > 0 ? Colors.green : Colors.red,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        hotel['available_rooms'] > 0 
                            ? 'Tersedia: ${hotel['available_rooms']} Kamar' 
                            : 'Kamar Penuh',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: hotel['available_rooms'] > 0 ? Colors.green : Colors.red,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        priceFormatted, 
                        style: const TextStyle(fontSize: 18, color: Colors.blueAccent, fontWeight: FontWeight.bold)
                      ),
                      const Text('/malam', style: TextStyle(color: Colors.grey, fontSize: 12)),
                    ],
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      selectedItemColor: Colors.blueAccent,
      unselectedItemColor: Colors.grey,
      currentIndex: 0,
      onTap: (index) {
        if (index == 1) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const MyBookingsScreen()),
          );
        }
      },
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Beranda'),
        BottomNavigationBarItem(icon: Icon(Icons.confirmation_number_outlined), label: 'Pesanan'),
        BottomNavigationBarItem(icon: Icon(Icons.favorite_border), label: 'Favorit'),
        BottomNavigationBarItem(icon: Icon(Icons.notifications_none), label: 'Info'),
      ],
    );
  }
}