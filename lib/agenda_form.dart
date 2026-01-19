import 'package:flutter/material.dart';
import 'agenda.dart';
import 'agenda_service.dart';

class AgendaForm extends StatefulWidget {
  final Agenda? agenda; // Menampung data agenda jika dalam mode edit

  const AgendaForm({super.key, this.agenda});

  @override
  State<AgendaForm> createState() => _AgendaFormState();
}

class _AgendaFormState extends State<AgendaForm> {
  final _judulController = TextEditingController();
  final _ketController = TextEditingController();
  final _service = AgendaService();

  @override
  void initState() {
    super.initState();
    // Jika ada data agenda yang dikirim, isi TextField dengan data tersebut
    if (widget.agenda != null) {
      _judulController.text = widget.agenda!.judul;
      _ketController.text = widget.agenda!.keterangan;
    }
  }

  @override
  void dispose() {
    _judulController.dispose();
    _ketController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Tentukan judul AppBar berdasarkan mode (Tambah atau Edit)
    bool isEdit = widget.agenda != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Agenda' : 'Tambah Agenda'),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _judulController, 
              decoration: const InputDecoration(
                labelText: 'Judul',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _ketController, 
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Keterangan',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () async {
                  String judul = _judulController.text;
                  String keterangan = _ketController.text;

                  if (judul.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Judul tidak boleh kosong")),
                    );
                    return;
                  }

                  if (isEdit) {
                    // JALANKAN UPDATE JIKA MODE EDIT
                    await _service.update(widget.agenda!.id!, Agenda(
                      judul: judul,
                      keterangan: keterangan,
                    ));
                  } else {
                    // JALANKAN CREATE JIKA MODE TAMBAH
                    await _service.create(Agenda(
                      judul: judul,
                      keterangan: keterangan,
                    ));
                  }

                  if (mounted) Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                child: Text(isEdit ? 'Perbarui' : 'Simpan', style: const TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}