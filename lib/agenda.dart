class Agenda {
  final int? id;
  final String judul;
  final String deskripsi;
  final String status;

  Agenda({this.id, required this.judul, required this.deskripsi, required this.status});

  factory Agenda.fromJson(Map<String, dynamic> json) {
    return Agenda(
      id: json['id'],
      judul: json['judul'] ?? '',
      deskripsi: json['deskripsi'] ?? '',
      status: json['status'] ?? 'pending',
    );
  }

  // BAGIAN PENTING: Kunci di sini (kiri) harus sama dengan Database Laravel
  Map<String, dynamic> toJson() => {
    'judul': judul,
    'deskripsi': deskripsi,
    'status': status,
  };
}