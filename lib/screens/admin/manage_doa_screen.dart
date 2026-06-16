import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../models/doa_model.dart';
import '../../services/doa_service.dart';

class ManageDoaScreen extends StatefulWidget {
  const ManageDoaScreen({super.key});

  @override
  State<ManageDoaScreen> createState() => _ManageDoaScreenState();
}

class _ManageDoaScreenState extends State<ManageDoaScreen> {
  final DoaService _doaService = DoaService();
  List<DoaModel> _doas = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDoas();
  }

  Future<void> _loadDoas() async {
    setState(() => _isLoading = true);
    final data = await _doaService.getDoas();
    setState(() {
      _doas = data;
      _isLoading = false;
    });
  }

  void _showDoaDialog({DoaModel? doa}) {
    final titleController = TextEditingController(text: doa?.title ?? '');
    final arabicController = TextEditingController(text: doa?.arabic ?? '');
    final latinController = TextEditingController(text: doa?.latin ?? '');
    final translationController = TextEditingController(text: doa?.translation ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(doa == null ? 'Tambah Doa Baru' : 'Edit Doa'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Judul Doa'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: arabicController,
                decoration: const InputDecoration(labelText: 'Teks Arab'),
                maxLines: 2,
                textAlign: TextAlign.right,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: latinController,
                decoration: const InputDecoration(labelText: 'Teks Latin'),
                maxLines: 2,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: translationController,
                decoration: const InputDecoration(labelText: 'Artinya'),
                maxLines: 3,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (titleController.text.isEmpty) return;

              final newDoa = DoaModel(
                id: doa?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                title: titleController.text,
                arabic: arabicController.text,
                latin: latinController.text,
                translation: translationController.text,
              );

              if (doa == null) {
                await _doaService.addDoa(newDoa);
              } else {
                await _doaService.updateDoa(newDoa);
              }

              if (mounted) {
                Navigator.pop(context);
                _loadDoas();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Berhasil menyimpan doa')),
                );
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteDoa(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Doa?'),
        content: const Text('Apakah Anda yakin ingin menghapus doa ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(context, true), 
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _doaService.deleteDoa(id);
      _loadDoas();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Doa Harian'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _doas.isEmpty
              ? const Center(child: Text('Belum ada doa.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _doas.length,
                  itemBuilder: (context, index) {
                    final doa = _doas[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        title: Text(doa.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(doa.translation, maxLines: 1, overflow: TextOverflow.ellipsis),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _showDoaDialog(doa: doa),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _deleteDoa(doa.id),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showDoaDialog(),
        backgroundColor: Colors.green,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
