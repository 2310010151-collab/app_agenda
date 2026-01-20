import 'dart:convert';
import 'package:http/http.dart' as http;
import 'agenda.dart';

class AgendaService {
  // PENTING:
  // Gunakan 'http://127.0.0.1:8000/api/agenda' jika run di Chrome/Browser
  // Gunakan 'http://10.0.2.2:8000/api/agenda' jika run di Emulator Android
  
  // Karena Anda sedang run di Chrome, pakai ini:
  final String baseUrl = 'http://127.0.0.1:8000/api/agenda'; 

  // 1. GET: Ambil semua agenda
  Future<List<Agenda>> getAgendas() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      List jsonResponse = json.decode(response.body);
      return jsonResponse.map((data) => Agenda.fromJson(data)).toList();
    } else {
      throw Exception('Gagal mengambil data agenda');
    }
  }

  // 2. POST: Tambah agenda baru
  Future<Agenda> createAgenda(Agenda agenda) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(agenda.toJson()),
    );

    if (response.statusCode == 201) {
      return Agenda.fromJson(json.decode(response.body)['data']);
    } else {
      throw Exception('Gagal mengirim data');
    }
  }

  // 3. PUT: Update agenda
  Future<Agenda> updateAgenda(Agenda agenda) async {
    final response = await http.put(
      Uri.parse('$baseUrl/${agenda.id}'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(agenda.toJson()),
    );

    if (response.statusCode == 200) {
      return Agenda.fromJson(json.decode(response.body)['data']);
    } else {
      throw Exception('Gagal update data');
    }
  }

  // 4. DELETE: Hapus agenda
  Future<void> deleteAgenda(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/$id'));

    if (response.statusCode != 200) {
      throw Exception('Gagal menghapus data');
    }
  }
}