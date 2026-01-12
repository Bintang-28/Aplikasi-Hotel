import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import 'dart:io';
import 'home_screen.dart';
import 'login_screen.dart';

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  final String baseUrl = 'https://jill-unreceding-marie.ngrok-free.dev/api';
  int _selectedIndex = 0;
  final ImagePicker _picker = ImagePicker();

  Future<List<dynamic>> fetchUsers() async {
    final response = await http.get(
      Uri.parse('$baseUrl/admin/users'),
      headers: {
        'Accept': 'application/json',
        'ngrok-skip-browser-warning': 'true',
      },
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Gagal memuat data user');
    }
  }

  Future<List<dynamic>> fetchHotels() async {
    final response = await http.get(
      Uri.parse('$baseUrl/hotels'),
      headers: {
        'Accept': 'application/json',
        'ngrok-skip-browser-warning': 'true',
      },
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Gagal memuat data hotel');
    }
  }

  Future<void> _deleteUser(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/admin/users/$id'),
        headers: {
          'Accept': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
      );
if (response.statusCode == 200) {
  if (mounted) setState(() {});
  ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User berhasil dihapus'), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      print("Error Delete User: $e");
    }
  }

  Future<void> _deleteHotel(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/admin/hotels/$id'),
        headers: {
          'Accept': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
      );
if (response.statusCode == 200) {
  if (mounted) setState(() {});
  ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Hotel berhasil dihapus'), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      print("Error Delete Hotel: $e");
    }
  }

  void _showAddUserDialog() {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    String selectedRole = 'user';
    bool obscurePassword = true;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text('Tambah User Baru'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Nama Lengkap'),
                  ),
                  TextField(
                    controller: emailController,
                    decoration: const InputDecoration(labelText: 'Email'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: passwordController,
                    obscureText: obscurePassword,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      helperText: 'Minimal 8 karakter',
                      suffixIcon: IconButton(
                        icon: Icon(obscurePassword ? Icons.visibility_off : Icons.visibility),
                        onPressed: () {
                          setStateDialog(() {
                            obscurePassword = !obscurePassword;
                          });
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: selectedRole,
                    items: ['user', 'admin']
                        .map((role) => DropdownMenuItem(value: role, child: Text(role)))
                        .toList(),
                    onChanged: (val) => selectedRole = val!,
                    decoration: const InputDecoration(labelText: 'Role/Akses'),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
              ElevatedButton(
                onPressed: () async {
                  final response = await http.post(
                    Uri.parse('$baseUrl/admin/users'),
                    headers: {
                      'Accept': 'application/json',
                      'ngrok-skip-browser-warning': 'true',
                    },
                    body: {
                      'name': nameController.text,
                      'email': emailController.text,
                      'password': passwordController.text,
                      'role': selectedRole,
                    },
                  );
                    if (response.statusCode == 201) {
                      nameController.dispose();
                      emailController.dispose();
                      passwordController.dispose();
                      Navigator.pop(context);
                      if (mounted) setState(() {});
                      ScaffoldMessenger.of(context).showSnackBar (
                      const SnackBar(content: Text('User berhasil ditambahkan'), backgroundColor: Colors.green),
                    );
                  }
                },
                child: const Text('Tambah'),
              ),
            ],
          );
        }
      ),
    );
  }

  void _showEditUserDialog(dynamic user) {
    final nameController = TextEditingController(text: user['name']);
    final emailController = TextEditingController(text: user['email']);
    final passwordController = TextEditingController();
    String selectedRole = user['role'] ?? 'user';
    bool obscurePassword = true;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text('Edit Akun Pengguna'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Nama Lengkap'),
                  ),
                  TextField(
                    controller: emailController,
                    decoration: const InputDecoration(labelText: 'Email'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: passwordController,
                    obscureText: obscurePassword,
                    decoration: InputDecoration(
                      labelText: 'Ganti Password (Kosongkan jika tidak diubah)',
                      helperText: 'Masukkan minimal 8 karakter',
                      suffixIcon: IconButton(
                        icon: Icon(obscurePassword ? Icons.visibility_off : Icons.visibility),
                        onPressed: () {
                          setStateDialog(() {
                            obscurePassword = !obscurePassword;
                          });
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: selectedRole,
                    items: ['user', 'admin']
                        .map((role) => DropdownMenuItem(value: role, child: Text(role)))
                        .toList(),
                    onChanged: (val) => selectedRole = val!,
                    decoration: const InputDecoration(labelText: 'Role/Akses'),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
              ElevatedButton(
                onPressed: () async {
                  Map<String, String> bodyData = {
                    'name': nameController.text,
                    'email': emailController.text,
                    'role': selectedRole,
                  };
                  if (passwordController.text.isNotEmpty) {
                    bodyData['password'] = passwordController.text;
                  }
                  final response = await http.put(
                    Uri.parse('$baseUrl/admin/users/${user['id']}'),
                    headers: {
                      'Accept': 'application/json',
                      'ngrok-skip-browser-warning': 'true',
                    },
                    body: bodyData,
                  );
if (response.statusCode == 200) {
  nameController.dispose();
  emailController.dispose();
  passwordController.dispose();
  Navigator.pop(context);
  if (mounted) setState(() {});
  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Data berhasil diperbarui'), backgroundColor: Colors.green),
                    );
                  }
                },
                child: const Text('Simpan'),
              ),
            ],
          );
        }
      ),
    );
  }

  void _showAddHotelDialog() {
    final stockController = TextEditingController();
    final nameController = TextEditingController();
    final locationController = TextEditingController();
    final priceController = TextEditingController();
    final descriptionController = TextEditingController();
    List<File> selectedImages = [];
    List<String> facilities = [];
    final facilityController = TextEditingController();
    bool isUploading = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text('Tambah Hotel Baru'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Hotel',
                      border: OutlineInputBorder(),
                      hintText: 'Contoh: Grand Serenity Resort',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: locationController,
                    decoration: const InputDecoration(
                      labelText: 'Lokasi',
                      border: OutlineInputBorder(),
                      hintText: 'Contoh: Kuta, Bali',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: priceController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'Harga (Rp) - HANYA ANGKA',
                      border: OutlineInputBorder(),
                      hintText: '1850000',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: stockController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'Total Stok Kamar',
                      border: OutlineInputBorder(),
                      hintText: 'Contoh: 10',
                      prefixIcon: Icon(Icons.meeting_room),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descriptionController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: 'Deskripsi',
                      border: const OutlineInputBorder(),
                      hintText: 'Deskripsi hotel minimal 10 karakter',
                      helperText: '${descriptionController.text.length}/10 karakter (minimal)',
                      helperStyle: TextStyle(
                        color: descriptionController.text.length >= 10 ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                      errorText: descriptionController.text.isNotEmpty && descriptionController.text.length < 10
                          ? 'Minimal 10 karakter'
                          : null,
                    ),
                    onChanged: (value) {
                      setStateDialog(() {});
                    },
                  ),
                  const SizedBox(height: 15),
                  const Text('Gambar Hotel', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: () async {
                      final images = await _picker.pickMultiImage(imageQuality: 80);
                      if (images.isNotEmpty) {
                        setStateDialog(() {
                          selectedImages = images.map((img) => File(img.path)).toList();
                        });
                      }
                    },
                    icon: const Icon(Icons.image),
                    label: const Text('Pilih Gambar'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                  ),
                  if (selectedImages.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        '✓ ${selectedImages.length} gambar dipilih',
                        style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                      ),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        'Pilih minimal 1 gambar',
                        style: TextStyle(color: Colors.red[400], fontSize: 12),
                      ),
                    ),
                  const SizedBox(height: 15),
                  const Text('Fasilitas (Optional)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: facilityController,
                    decoration: InputDecoration(
                      labelText: 'Tambah fasilitas',
                      border: const OutlineInputBorder(),
                      hintText: 'Contoh: WiFi, AC, Parkir',
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.add_circle),
                        onPressed: () {
                          if (facilityController.text.trim().isNotEmpty) {
                            setStateDialog(() {
                              facilities.add(facilityController.text.trim());
                              facilityController.clear();
                            });
                          }
                        },
                      ),
                    ),
                  ),
                  if (facilities.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 12.0),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: facilities.map((f) {
                          return Chip(
                            label: Text(f),
                            deleteIcon: const Icon(Icons.close),
                            onDeleted: () {
                              setStateDialog(() => facilities.remove(f));
                            },
                            backgroundColor: Colors.blue[50],
                          );
                        }).toList(),
                      ),
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: !isUploading ? () => Navigator.pop(context) : null,
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: !isUploading
                    ? () async {
                        if (nameController.text.trim().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('❌ Nama hotel wajib diisi'), backgroundColor: Colors.red),
                          );
                          return;
                        }
                        if (locationController.text.trim().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('❌ Lokasi wajib diisi'), backgroundColor: Colors.red),
                          );
                          return;
                        }
                        if (priceController.text.trim().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('❌ Harga wajib diisi'), backgroundColor: Colors.red),
                          );
                          return;
                        }
                        final price = int.tryParse(priceController.text.trim());
                        if (price == null || price <= 0) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('❌ Harga harus angka positif'), backgroundColor: Colors.red),
                          );
                          return;
                        }
                        if (descriptionController.text.trim().length < 10) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('❌ Deskripsi minimal 10 karakter (${descriptionController.text.trim().length}/10)'),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }
                        if (selectedImages.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('❌ Pilih minimal 1 gambar'), backgroundColor: Colors.red),
                          );
                          return;
                        }

                        setStateDialog(() => isUploading = true);

                        try {
                          var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/admin/hotels'));
                          request.headers['ngrok-skip-browser-warning'] = 'true';
                          request.fields['name'] = nameController.text.trim();
                          request.fields['location'] = locationController.text.trim();
                          request.fields['price'] = price.toString();
                          request.fields['total_rooms'] = stockController.text.trim();
                          request.fields['description'] = descriptionController.text.trim();

                          for (int i = 0; i < facilities.length; i++) {
                            request.fields['facilities[$i]'] = facilities[i];
                          }

                          for (int i = 0; i < selectedImages.length; i++) {
                            request.files.add(
                              await http.MultipartFile.fromPath('images[]', selectedImages[i].path),
                            );
                          }

                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (context) => const Center(child: CircularProgressIndicator()),
                          );

                          var response = await request.send();
                          if (context.mounted) Navigator.pop(context);

                          if (response.statusCode == 201) {
                          if (context.mounted) {
                            nameController.dispose();
                            locationController.dispose();
                            priceController.dispose();
                            descriptionController.dispose();
                            facilityController.dispose();
                            Navigator.pop(context);
                            if (mounted) setState(() {});
                          }
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('✓ Hotel berhasil ditambahkan'), backgroundColor: Colors.green),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Gagal: ${response.statusCode}'), backgroundColor: Colors.red),
                            );
                          }
                        } catch (e) {
                          if (context.mounted) Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
                          );
                        }
                      }
                    : null,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                child: isUploading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Colors.white)),
                      )
                    : const Text('Tambah'),
              ),
            ],
          );
        }
      ),
    );
  }

  void _showEditHotelDialog(dynamic hotel) {
    final nameController = TextEditingController(text: hotel['name']);
    final locationController = TextEditingController(text: hotel['location']);
    final priceController = TextEditingController(text: hotel['price'].toString());
    final stockController = TextEditingController(text: hotel['total_rooms'].toString());
    final descriptionController = TextEditingController(text: hotel['description']);
    List<File> selectedImages = [];
    List<String> facilities = [];
    if (hotel['facilities'] != null) {
      facilities = List<String>.from((hotel['facilities'] as List).map((f) => f['name']));
    }
    final facilityController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text('Edit Hotel'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Nama Hotel')),
                  TextField(controller: locationController, decoration: const InputDecoration(labelText: 'Lokasi')),
                  TextField(
                    controller: priceController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(labelText: 'Harga (Rp)'),
                  ),
                  TextField(
                    controller: stockController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'Total Stok Kamar',
                      hintText: 'Contoh: 10',
                    ),
                  ),
                  TextField(
                    controller: descriptionController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: 'Deskripsi',
                      helperText: '${descriptionController.text.length}/10 karakter',
                      helperStyle: TextStyle(
                        color: descriptionController.text.length >= 10 ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onChanged: (value) => setStateDialog(() {}),
                  ),
                  const SizedBox(height: 15),
                  ElevatedButton.icon(
                    onPressed: () async {
                      final images = await _picker.pickMultiImage(imageQuality: 80);
                      if (images.isNotEmpty) {
                        setStateDialog(() {
                          selectedImages = images.map((img) => File(img.path)).toList();
                        });
                      }
                    },
                    icon: const Icon(Icons.image),
                    label: const Text('Ganti Gambar'),
                  ),
                  if (selectedImages.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text('${selectedImages.length} gambar baru', style: const TextStyle(color: Colors.green)),
                    ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: facilityController,
                    decoration: InputDecoration(
                      labelText: 'Tambah fasilitas',
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: () {
                          if (facilityController.text.isNotEmpty) {
                            setStateDialog(() {
                              facilities.add(facilityController.text);
                              facilityController.clear();
                            });
                          }
                        },
                      ),
                    ),
                  ),
                  if (facilities.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Wrap(
                        spacing: 8,
                        children: facilities.map((f) {
                          return Chip(
                            label: Text(f),
                            onDeleted: () => setStateDialog(() => facilities.remove(f)),
                          );
                        }).toList(),
                      ),
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
              ElevatedButton(
                onPressed: () async {
                  if (descriptionController.text.trim().length < 10) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Deskripsi minimal 10 karakter'), backgroundColor: Colors.red),
                    );
                    return;
                  }

                  var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/admin/hotels/${hotel['id']}'));
                  request.headers['ngrok-skip-browser-warning'] = 'true';
                  request.fields['_method'] = 'PUT';
                  request.fields['name'] = nameController.text;
                  request.fields['location'] = locationController.text;
                  request.fields['price'] = priceController.text;
                  request.fields['total_rooms'] = stockController.text;
                  request.fields['description'] = descriptionController.text;

                  for (int i = 0; i < facilities.length; i++) {
                    request.fields['facilities[$i]'] = facilities[i];
                  }

                  if (selectedImages.isNotEmpty) {
                    for (var image in selectedImages) {
                      request.files.add(await http.MultipartFile.fromPath('images[]', image.path));
                    }
                  }

                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (context) => const Center(child: CircularProgressIndicator()),
                  );

                  var response = await request.send();
                  if (context.mounted) Navigator.pop(context);

                  if (response.statusCode == 200) {
if (context.mounted) {
  nameController.dispose();
  locationController.dispose();
  priceController.dispose();
  descriptionController.dispose();
  facilityController.dispose();
  Navigator.pop(context);
  if (mounted) setState(() {});
}
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Hotel berhasil diperbarui'), backgroundColor: Colors.green),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Gagal: ${response.statusCode}'), backgroundColor: Colors.red),
                    );
                  }
                },
                child: const Text('Simpan'),
              ),
            ],
          );
        }
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_selectedIndex == 0 ? 'Panel Admin - User' : 'Panel Admin - Hotel'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.orange),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.admin_panel_settings, size: 60, color: Colors.white),
                  SizedBox(height: 10),
                  Text('Administrator', style: TextStyle(color: Colors.white, fontSize: 20)),
                ],
              ),
            ),
            ListTile(
  leading: const Icon(Icons.home),
  title: const Text('Beranda Utama'),
  onTap: () {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const HomeScreen(role: 'admin')),
      (route) => false,
    );
  },
),
            ListTile(
              leading: const Icon(Icons.people),
              title: const Text('Manajemen User'),
              selected: _selectedIndex == 0,
              onTap: () {
                setState(() => _selectedIndex = 0);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.hotel),
              title: const Text('Manajemen Hotel'),
              selected: _selectedIndex == 1,
              onTap: () {
                setState(() => _selectedIndex = 1);
                Navigator.pop(context);
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const LoginScreen()), (route) => false);
              },
            ),
          ],
        ),
      ),
      body: _selectedIndex == 0 ? _buildUserManagement() : _buildHotelManagement(),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton.extended(
              onPressed: _showAddUserDialog,
              backgroundColor: Colors.orange,
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text('Tambah User', style: TextStyle(color: Colors.white)),
            )
          : FloatingActionButton.extended(
              onPressed: _showAddHotelDialog,
              backgroundColor: Colors.orange,
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text('Tambah Hotel', style: TextStyle(color: Colors.white)),
            ),
    );
  }

  Widget _buildUserManagement() {
    return FutureBuilder<List<dynamic>>(
      future: fetchUsers(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('Tidak ada data user.'));
        }
        final users = snapshot.data!;
        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Daftar Akun Pengguna', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final user = users[index];
                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: user['role'] == 'admin' ? Colors.orange : Colors.blue,
                          child: Text(user['name'][0].toUpperCase(), style: const TextStyle(color: Colors.white)),
                        ),
                        title: Text(user['name']),
                        subtitle: Text("${user['email']}\nRole: ${user['role']}"),
                        isThreeLine: true,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _showEditUserDialog(user)),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('Hapus User?'),
                                    content: const Text('Tindakan ini tidak dapat dibatalkan.'),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(context);
                                          _deleteUser(user['id']);
                                        },
                                        child: const Text('Hapus', style: TextStyle(color: Colors.red)),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHotelManagement() {
    return FutureBuilder<List<dynamic>>(
      future: fetchHotels(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.hotel_outlined, size: 80, color: Colors.grey),
                SizedBox(height: 16),
                Text('Belum ada data hotel', style: TextStyle(fontSize: 16, color: Colors.grey)),
                SizedBox(height: 8),
                Text('Tekan tombol + untuk menambah hotel', style: TextStyle(color: Colors.grey)),
              ],
            ),
          );
        }
        final hotels = snapshot.data!;
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: hotels.length,
          itemBuilder: (context, index) {
            final hotel = hotels[index];
            return Card(
              elevation: 2,
              margin: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                    child: Image.network(
                      'https://jill-unreceding-marie.ngrok-free.dev/storage/${hotel['image']}',
                      height: 150,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        height: 150,
                        color: Colors.grey[300],
                        child: const Icon(Icons.broken_image, size: 50, color: Colors.grey),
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
                            Expanded(child: Text(hotel['name'], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
                            Row(
                              children: [
                                const Icon(Icons.star, color: Colors.orange, size: 18),
                                Text(' ${hotel['rating']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.location_on, color: Colors.grey, size: 14),
                            const SizedBox(width: 4),
                            Text(hotel['location'], style: const TextStyle(color: Colors.grey, fontSize: 13)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Rp ${hotel['price'].toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}',
                          style: const TextStyle(fontSize: 16, color: Colors.blueAccent, fontWeight: FontWeight.bold),
                        ),
                        // Di bawah teks harga
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.door_sliding, size: 16, color: Colors.grey[600]),
                            const SizedBox(width: 4),
                            Text(
                              'Total Kapasitas: ${hotel['total_rooms']} Kamar',
                              style: TextStyle(color: Colors.grey[700], fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton.icon(
                              onPressed: () => _showEditHotelDialog(hotel),
                              icon: const Icon(Icons.edit, size: 18),
                              label: const Text('Edit'),
                            ),
                            TextButton.icon(
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('Hapus Hotel?'),
                                    content: Text('Yakin ingin menghapus ${hotel['name']}?'),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(context);
                                          _deleteHotel(hotel['id']);
                                        },
                                        child: const Text('Hapus', style: TextStyle(color: Colors.red)),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              icon: const Icon(Icons.delete, size: 18, color: Colors.red),
                              label: const Text('Hapus', style: TextStyle(color: Colors.red)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}