import 'package:dio/dio.dart';

class ApiService {
  // Ganti URL ini setiap kali ngrok dinyalakan ulang
  static const String baseUrl = "https://jill-unreceding-marie.ngrok-free.dev/api";

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      headers: {
        'Accept': 'application/json',
        'ngrok-skip-browser-warning': 'true', // Menghindari layar peringatan ngrok
      },
    ),
  );

  // Fungsi untuk mengambil data dari Laravel
  Future<Response?> getLaravelData(String endpoint) async {
    try {
      final response = await _dio.get(endpoint);
      return response;
    } catch (e) {
      print("Error koneksi: $e");
      return null;
    }
  }
}