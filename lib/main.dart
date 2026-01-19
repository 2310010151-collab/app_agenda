import 'package:flutter/material.dart';

// ====================
// 1. Model Data
// ====================
class Agenda {
  String id;
  String title;
  String description;
  Color accentColor; // Menambahkan warna aksen untuk desain unik

  Agenda({
    required this.id,
    required this.title,
    required this.description,
    required this.accentColor,
  });
}

void main() {
  runApp(const AgendaApp());
}

class AgendaApp extends StatelessWidget {
  const AgendaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Unique Agenda CRUD',
      debugShowCheckedModeBanner: false,
      // Desain Tema: Menggunakan latar belakang off-white agar kartu menonjol
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          elevation: 1,
          titleTextStyle: TextStyle(
            color: Colors.black87,
            fontSize: 22,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
      ),
      home: const AgendaHomeScreen(),
    );
  }
}

class AgendaHomeScreen extends StatefulWidget {
  const AgendaHomeScreen({super.key});

  @override
  State<AgendaHomeScreen> createState() => _AgendaHomeScreenState();
}

class _AgendaHomeScreenState extends State<AgendaHomeScreen> {
  // ====================
  // 2. State (Data Dummy Awal)
  // ====================
  List<Agenda> agendaList = [
    Agenda(
      id: DateTime.now().toString(),
      title: "Meeting Proyek AI",
      description: "Membahas implementasi desain unik pada Flutter.",
      accentColor: const Color(0xFF6C63FF), // Ungu modern
    ),
    Agenda(
      id: DateTime.now().add(const Duration(seconds: 1)).toString(),
      title: "Belanja Bulanan",
      description: "Jangan lupa beli susu, telur, dan kopi.",
      accentColor: const Color(0xFFFF6584), // Pink/Merah modern
    ),
  ];

  // Palet warna untuk aksen kartu secara siklis
  final List<Color> accentColors = [
    const Color(0xFF6C63FF), // Ungu
    const Color(0xFFFF6584), // Pink/Merah
    const Color(0xFF3BDEAC), // Teal/Hijau
    const Color(0xFFFFBC00), // Kuning/Oranye
  ];

  // Controllers untuk form
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  // ====================
  // 3. Fungsi CRUD
  // ====================

  // CREATE: Menambah agenda baru
  void _addAgenda(String title, String desc) {
    setState(() {
      agendaList.insert(
        0, // Tambahkan ke paling atas
        Agenda(
          id: DateTime.now().toString(),
          title: title,
          description: desc,
          // Pilih warna berdasarkan urutan untuk variasi visual
          accentColor: accentColors[agendaList.length % accentColors.length],
        ),
      );
    });
  }

  // UPDATE: Mengedit agenda yang ada
  void _updateAgenda(String id, String newTitle, String newDesc) {
    setState(() {
      final index = agendaList.indexWhere((element) => element.id == id);
      if (index != -1) {
        agendaList[index].title = newTitle;
        agendaList[index].description = newDesc;
      }
    });
  }

  // DELETE: Menghapus agenda
  void _deleteAgenda(String id) {
    setState(() {
      agendaList.removeWhere((item) => item.id == id);
    });
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Agenda dihapus"), duration: Duration(seconds: 1)));
  }


  // ====================
  // 4. UI & Widgets
  // ====================

  // Menampilkan Modal Bottom Sheet untuk Tambah/Edit
  void _showAgendaFormPanel({Agenda? itemToEdit}) {
    bool isEditing = itemToEdit != null;

    if (isEditing) {
      _titleController.text = itemToEdit.title;
      _descController.text = itemToEdit.description;
    } else {
      _titleController.clear();
      _descController.clear();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Agar bisa naik saat keyboard muncul
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(25.0),
              topRight: Radius.circular(25.0),
            ),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            top: 25,
            left: 20,
            right: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isEditing ? "Edit Agenda" : "Agenda Baru",
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 20),
              // Desain Input Field yang bersih
              _buildModernTextField(
                controller: _titleController,
                label: "Judul",
                icon: Icons.title,
              ),
              const SizedBox(height: 15),
              _buildModernTextField(
                controller: _descController,
                label: "Keterangan",
                icon: Icons.description,
                maxLines: 3,
              ),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () {
                    final title = _titleController.text;
                    final desc = _descController.text;

                    if (title.isEmpty) return;

                    if (isEditing) {
                      _updateAgenda(itemToEdit.id, title, desc);
                    } else {
                      _addAgenda(title, desc);
                    }

                    Navigator.pop(context); // Tutup modal
                    _titleController.clear();
                    _descController.clear();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigoAccent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 2,
                  ),
                  child: Text(
                    isEditing ? "Update Agenda" : "Simpan Agenda",
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Widget Helper untuk Text Field Kustom
  Widget _buildModernTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(15),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          border: InputBorder.none,
          icon: Icon(icon, color: Colors.grey[500]),
          labelText: label,
          labelStyle: TextStyle(color: Colors.grey[600]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Jurnal Agenda"),
        centerTitle: false,
      ),
      body: agendaList.isEmpty
          ? Center(
              child: Text(
                "Belum ada agenda.\nTap + untuk menambah.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[400], fontSize: 16),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: agendaList.length,
              itemBuilder: (context, index) {
                final item = agendaList[index];
                return _buildUniqueAgendaCard(item);
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAgendaFormPanel(),
        backgroundColor: Colors.indigoAccent,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("Tambah", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  // ====================
  // 5. Implementasi Desain Kartu Unik (Core Design)
  // ====================
  Widget _buildUniqueAgendaCard(Agenda item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            offset: const Offset(0, 4),
            blurRadius: 12,
          ),
        ],
      ),
      // ClipRRect digunakan agar aksen warna di kiri mengikuti bentuk rounded border
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Aksen Warna Unik di Kiri
              Container(
                width: 6,
                decoration: BoxDecoration(
                  color: item.accentColor,
                ),
              ),
              // Konten Agenda
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF2D3142), // Warna teks dark modern
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600], // Warna keterangan lebih soft
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Tombol Aksi (Edit & Delete)
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: Icon(Icons.edit_outlined, color: Colors.grey[500], size: 20),
                    onPressed: () => _showAgendaFormPanel(itemToEdit: item),
                    tooltip: "Edit",
                  ),
                  IconButton(
                    icon: Icon(Icons.delete_outline_rounded, color: Colors.red[300], size: 20),
                    onPressed: () => _deleteAgenda(item.id),
                     tooltip: "Hapus",
                  ),
                ],
              ),
              const SizedBox(width: 4),
            ],
          ),
        ),
      ),
    );
  }
}