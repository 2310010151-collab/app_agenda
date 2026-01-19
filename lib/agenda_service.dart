import 'package:dio/dio.dart';
import 'agenda.dart';

class AgendaService {
  // Gunakan localhost untuk Chrome, gunakan 10.0.2.2 untuk Emulator Android
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'http://localhost:8000/api',
    connectTimeout: const Duration(seconds: 10), // Durasi ditambah agar tidak mudah timeout
    receiveTimeout: const Duration(seconds: 10),
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
  ));

  // Ambil semua data
  Future<List<Agenda>> getAll() async {
    try {
      final response = await _dio.get('/agenda');
      if (response.statusCode == 200) {
        return (response.data as List).map((json) => Agenda.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      throw Exception("Gagal ambil data: $e");
    }
  }

  // Tambah data baru
  Future<void> create(Agenda agenda) async {
    try {
      await _dio.post('/agenda', data: agenda.toJson());
    } catch (e) {
      throw Exception("Gagal menambah data: $e");
    }
  }

  // Update data lama
  Future<void> update(int id, Agenda agenda) async {
    try {
      // Pastikan endpoint di Laravel adalah /api/agenda/{id}
      await _dio.put('/agenda/$id', data: agenda.toJson());
    } catch (e) {
      throw Exception("Gagal memperbarui data: $e");
    }
  }

  // Hapus data
  Future<void> delete(int id) async {
    try {
      await _dio.delete('/agenda/$id');
    } catch (e) {
      throw Exception("Gagal menghapus data: $e");
    }
  }
}