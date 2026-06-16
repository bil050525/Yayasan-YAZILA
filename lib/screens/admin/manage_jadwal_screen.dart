import 'package:flutter/material.dart';
import '../../models/jadwal_model.dart';
import '../../services/jadwal_service.dart';

class ManageJadwalScreen extends StatefulWidget {
  const ManageJadwalScreen({super.key});

  @override
  State<ManageJadwalScreen> createState() => _ManageJadwalScreenState();
}

class _ManageJadwalScreenState extends State<ManageJadwalScreen> {
  final JadwalService _jadwalService = JadwalService();
  List<JadwalModel> _list = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final data = await _jadwalService.getJadwal();
    setState(() {
      _list = data;
      _isLoading = false;
    });
  }

  void _showDialog({JadwalModel? item}) {
    final titleController = TextEditingController(text: item?.title ?? '');
    final speakerController = TextEditingController(text: item?.speaker ?? '');
    final timeController = TextEditingController(text: item?.time ?? '');
    final locationController = TextEditingController(text: item?.location ?? '');
    String selectedType = item?.type ?? 'Umum';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(item == null ? 'Tambah Jadwal Kajian' : 'Edit Jadwal'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Tema Kajian')),
                TextField(controller: speakerController, decoration: const InputDecoration(labelText: 'Ustadz/Pemateri')),
                TextField(controller: timeController, decoration: const InputDecoration(labelText: 'Waktu (Hari, Tgl, Jam)')),
                TextField(controller: locationController, decoration: const InputDecoration(labelText: 'Lokasi')),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedType,
                  decoration: const InputDecoration(labelText: 'Jenis Kajian'),
                  items: ['Umum', 'Rutin Minguuan', 'Kajian Akbar', 'Khusus Ikhwan', 'Khusus Akhwat']
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (val) => setDialogState(() => selectedType = val!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () async {
                if (titleController.text.isEmpty) return;
                final newItem = JadwalModel(
                  id: item?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                  title: titleController.text,
                  speaker: speakerController.text,
                  time: timeController.text,
                  location: locationController.text,
                  type: selectedType,
                );
                if (item == null) await _jadwalService.addJadwal(newItem);
                else await _jadwalService.updateJadwal(newItem);
                if (mounted) {
                  Navigator.pop(context);
                  _loadData();
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Jadwal Kajian'), backgroundColor: Colors.white, foregroundColor: Colors.black, elevation: 0),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _list.isEmpty
              ? const Center(child: Text('Belum ada jadwal kajian.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _list.length,
                  itemBuilder: (context, index) {
                    final item = _list[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${item.speaker} • ${item.time}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _showDialog(item: item)),
                            IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () async {
                               await _jadwalService.deleteJadwal(item.id);
                               _loadData();
                            }),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showDialog(),
        backgroundColor: const Color(0xFF1B5E20),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
