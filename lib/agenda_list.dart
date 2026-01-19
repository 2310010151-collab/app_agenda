import 'package:flutter/material.dart';
import 'agenda.dart';
import 'agenda_service.dart';
import 'agenda_form.dart';

class AgendaList extends StatefulWidget {
  const AgendaList({super.key});

  @override
  State<AgendaList> createState() => _AgendaListState();
}

class _AgendaListState extends State<AgendaList> {
  final AgendaService _service = AgendaService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Agenda REYAN_5G'),
        backgroundColor: Colors.blue,
        centerTitle: true,
      ),
      body: FutureBuilder<List<Agenda>>(
        future: _service.getAll(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } 
          
          if (snapshot.hasError) {
            return Center(child: Text("Koneksi Gagal: ${snapshot.error}"));
          } 

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Data Masih Kosong"));
          }

          return ListView.separated(
            itemCount: snapshot.data!.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final item = snapshot.data![i];
              return ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Colors.blue, // Sudah diperbaiki dari blueIndexed
                  child: Icon(Icons.event_note, color: Colors.white),
                ),
                title: Text(
                  item.judul.isEmpty ? "Tanpa Judul" : item.judul,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(item.keterangan),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // TOMBOL EDIT
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.orange),
                      onPressed: () async {
                        // Arahkan ke form dengan membawa data item untuk diedit
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AgendaForm(agenda: item),
                          ),
                        );
                        setState(() {}); // Refresh setelah kembali dari edit
                      },
                    ),
                    // TOMBOL HAPUS
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () async {
                        await _service.delete(item.id!);
                        setState(() {}); // Refresh setelah hapus
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AgendaForm()),
          );
          setState(() {}); 
        },
      ),
    );
  }
}