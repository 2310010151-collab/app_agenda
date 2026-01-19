class Agenda {
  final int? id;
  final String judul;
  final String keterangan;

  Agenda({this.id, required this.judul, required this.keterangan});

  factory Agenda.fromJson(Map<String, dynamic> json) {
    return Agenda(
      id: json['id'],
      // Perbaikan: Cek 'judul' (kecil) ATAU 'Judul' (besar) dari database
      judul: json['judul'] ?? json['Judul'] ?? '', 
      keterangan: json['keterangan'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'judul': judul,
    'keterangan': keterangan,
  };
}