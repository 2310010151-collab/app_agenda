import 'package:flutter/material.dart';
import 'agenda_service.dart'; // Pastikan file ini ada
import 'agenda.dart'; // Pastikan file model ini ada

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
  final AgendaService _agendaService = AgendaService();
  List<Agenda> agendaList = [];
  bool isLoading = true;

  // Palet warna untuk aksen kartu (Frontend Only)
  final List<Color> accentColors = [
    const Color(0xFF6C63FF), // Ungu
    const Color(0xFFFF6584), // Pink/Merah
    const Color(0xFF3BDEAC), // Teal/Hijau
    const Color(0xFFFFBC00), // Kuning/Oranye
  ];

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchAgendas();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  // ====================
  // 1. FUNGSI API (TERHUBUNG KE LARAVEL)
  // ====================

  // GET: Ambil data dari Database
  Future<void> _fetchAgendas() async {
    try {
      final data = await _agendaService.getAgendas();
      setState(() {
        agendaList = data;
        isLoading = false;
      });
    } catch (e) {
      print(e);
      setState(() => isLoading = false);
    }
  }

  // CREATE: Tambah ke Database
  Future<void> _addAgenda(String title, String desc) async {
    try {
      await _agendaService.createAgenda(Agenda(
        judul: title,
        deskripsi: desc,
        status: 'pending',
      ));
      _fetchAgendas(); // Refresh list setelah simpan
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Berhasil disimpan ke Server")));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal menyimpan: $e")));
    }
  }

  // UPDATE: Edit data di Database
  Future<void> _updateAgenda(int id, String newTitle, String newDesc) async {
    try {
      await _agendaService.updateAgenda(Agenda(
        id: id,
        judul: newTitle,
        deskripsi: newDesc,
        status: 'pending',
      ));
      _fetchAgendas();
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Data berhasil diupdate")));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal update: $e")));
    }
  }

  // DELETE: Hapus dari Database
  Future<void> _deleteAgenda(int id) async {
    try {
      await _agendaService.deleteAgenda(id);
      _fetchAgendas();
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Agenda dihapus dari Server")));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal menghapus: $e")));
    }
  }

  // ====================
  // UI & Widgets
  // ====================

  void _showAgendaFormPanel({Agenda? itemToEdit}) {
    bool isEditing = itemToEdit != null;

    if (isEditing) {
      _titleController.text = itemToEdit.judul;
      _descController.text = itemToEdit.deskripsi;
    } else {
      _titleController.clear();
      _descController.clear();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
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
                      // Pastikan ID tidak null saat update
                      if (itemToEdit.id != null) {
                        _updateAgenda(itemToEdit.id!, title, desc);
                      }
                    } else {
                      _addAgenda(title, desc);
                    }

                    Navigator.pop(context);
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
        title: const Text("Jurnal Agenda (Online)"),
        centerTitle: false,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : agendaList.isEmpty
              ? Center(
                  child: Text(
                    "Belum ada data dari Server.\nTap + untuk menambah.",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey[400], fontSize: 16),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: agendaList.length,
                  itemBuilder: (context, index) {
                    final item = agendaList[index];
                    // Tentukan warna berdasarkan index agar variatif
                    final color = accentColors[index % accentColors.length];
                    return _buildUniqueAgendaCard(item, color);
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

  Widget _buildUniqueAgendaCard(Agenda item, Color accentColor) {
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
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 6,
                decoration: BoxDecoration(color: accentColor),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.judul, // Menggunakan 'judul' sesuai Model
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF2D3142),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item.deskripsi, // Menggunakan 'deskripsi' sesuai Model
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: Icon(Icons.edit_outlined, color: Colors.grey[500], size: 20),
                    onPressed: () => _showAgendaFormPanel(itemToEdit: item),
                  ),
                  IconButton(
                    icon: Icon(Icons.delete_outline_rounded, color: Colors.red[300], size: 20),
                    // Pastikan ID tidak null sebelum delete
                    onPressed: item.id != null ? () => _deleteAgenda(item.id!) : null,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}