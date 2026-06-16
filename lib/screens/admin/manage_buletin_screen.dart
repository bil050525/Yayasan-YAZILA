import 'package:flutter/material.dart';
import '../../models/buletin_model.dart';
import '../../services/buletin_service.dart';
import 'package:intl/intl.dart';

class ManageBuletinScreen extends StatefulWidget {
  const ManageBuletinScreen({super.key});

  @override
  State<ManageBuletinScreen> createState() => _ManageBuletinScreenState();
}

class _ManageBuletinScreenState extends State<ManageBuletinScreen> {
  final BuletinService _buletinService = BuletinService();
  List<BuletinModel> _list = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final data = await _buletinService.getBuletin();
    setState(() {
      _list = data;
      _isLoading = false;
    });
  }

  void _showDialog({BuletinModel? item}) {
    final titleController = TextEditingController(text: item?.title ?? '');
    final authorController = TextEditingController(text: item?.author ?? 'Tim Dakwah Yayasan');
    final contentController = TextEditingController(text: item?.content ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(item == null ? 'Tulis Buletin Baru' : 'Edit Buletin'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Judul Artikel')),
              TextField(controller: authorController, decoration: const InputDecoration(labelText: 'Penulis')),
              const SizedBox(height: 8),
              TextField(
                controller: contentController, 
                decoration: const InputDecoration(labelText: 'Isi Artikel', alignLabelWithHint: true),
                maxLines: 8,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              if (titleController.text.isEmpty) return;
              final newItem = BuletinModel(
                id: item?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                title: titleController.text,
                author: authorController.text,
                content: contentController.text,
                date: item?.date ?? DateFormat('dd MMM yyyy').format(DateTime.now()),
              );
              if (item == null) await _buletinService.addBuletin(newItem);
              else await _buletinService.updateBuletin(newItem);
              if (mounted) {
                Navigator.pop(context);
                _loadData();
              }
            },
            child: const Text('Terbitkan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Buletin Islami'), backgroundColor: Colors.white, foregroundColor: Colors.black, elevation: 0),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _list.isEmpty
              ? const Center(child: Text('Belum ada artikel yang diterbitkan.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _list.length,
                  itemBuilder: (context, index) {
                    final item = _list[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${item.author} • ${item.date}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _showDialog(item: item)),
                            IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () async {
                               await _buletinService.deleteBuletin(item.id);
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
        child: const Icon(Icons.edit_note, color: Colors.white),
      ),
    );
  }
}
