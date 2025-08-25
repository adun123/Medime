import 'package:dio/dio.dart';

class ScheduleService {
  final Dio _dio = Dio();

  Future<List<Map<String, dynamic>>> fetchSchedules() async {
    try {
      final response = await _dio.get(
        'http://127.0.0.1:8000/api/jadwal', // Pastikan API ini bisa diakses tanpa token
      );

      if (response.statusCode == 200) {
        return List<Map<String, dynamic>>.from(response.data['data']);
      } else {
        throw Exception('Gagal memuat jadwal');
      }
    } catch (e) {
      print('Error fetch: $e');
      return [];
    }
  }
}
