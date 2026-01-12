import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final String baseUrl = 'https://jill-unreceding-marie.ngrok-free.dev/api';
  final String storageUrl = 'https://jill-unreceding-marie.ngrok-free.dev/storage/';
  
  Map<String, dynamic>? userData;
  bool isLoading = true;
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('user_id');
    if (userId == null) return;

    try {
      final response = await http.get(Uri.parse('$baseUrl/user/$userId'));
      if (response.statusCode == 200) {
        setState(() {
          userData = jsonDecode(response.body);
          _nameController.text = userData!['name'];
          _emailController.text = userData!['email'];
          isLoading = false;
        });
      }
    } catch (e) {
      print('Error: $e');
    }
  }

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() => _imageFile = File(pickedFile.path));
    }
  }

  Future<void> _updateProfile() async {
    setState(() => isLoading = true);
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('user_id');

    try {
      var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/user/$userId/update'));
      request.fields['name'] = _nameController.text;
      request.fields['email'] = _emailController.text;
      if (_passwordController.text.isNotEmpty) {
        request.fields['password'] = _passwordController.text;
      }

      if (_imageFile != null) {
        request.files.add(await http.MultipartFile.fromPath('image', _imageFile!.path));
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profil diperbarui!')));
        _fetchProfile();
      }
    } catch (e) {
      print("Update error: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profil'), backgroundColor: Colors.blueAccent),
      body: isLoading 
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                GestureDetector(
                  onTap: _pickImage,
                  child: CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.grey[200],
                    backgroundImage: _imageFile != null 
                      ? FileImage(_imageFile!) 
                      : (userData!['profile_photo'] != null 
                          ? NetworkImage(storageUrl + userData!['profile_photo']) 
                          : null) as ImageProvider?,
                    child: userData!['profile_photo'] == null && _imageFile == null
                      ? const Icon(Icons.camera_alt, size: 40, color: Colors.blueAccent)
                      : null,
                  ),
                ),
                const SizedBox(height: 20),
                TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Nama Lengkap')),
                TextField(controller: _emailController, decoration: const InputDecoration(labelText: 'Email')),
                TextField(
                  controller: _passwordController, 
                  decoration: const InputDecoration(labelText: 'Password Baru (Opsional)'),
                  obscureText: true,
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _updateProfile,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, padding: const EdgeInsets.all(15)),
                    child: const Text('Simpan Perubahan', style: TextStyle(color: Colors.white)),
                  ),
                )
              ],
            ),
          ),
    );
  }
}