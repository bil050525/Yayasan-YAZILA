import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/program_model.dart';
import '../../services/program_service.dart';

class ManageProgramsScreen extends StatefulWidget {
  const ManageProgramsScreen({super.key});

  @override
  State<ManageProgramsScreen> createState() => _ManageProgramsScreenState();
}

class _ManageProgramsScreenState extends State<ManageProgramsScreen> {
  final ProgramService _programService = ProgramService();
  final ImagePicker _picker = ImagePicker();
  List<ProgramModel> _list = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final data = await _programService.getPrograms();
    setState(() {
      _list = data;
      _isLoading = false;
    });
  }

  void _showDialog({ProgramModel? item}) {
    final titleController = TextEditingController(text: item?.title ?? '');
    final descController = TextEditingController(text: item?.description ?? '');
    final targetController = TextEditingController(text: item?.targetAmount.toString() ?? '');
    final collectedController = TextEditingController(text: item?.collectedAmount.toString() ?? '0');
    String selectedImagePath = item?.imageUrl ?? '';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(item == null ? 'Tambah Program Baru' : 'Edit Program'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  onTap: () async {
                    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
                    if (image != null) setDialogState(() => selectedImagePath = image.path);
                  },
                  child: Container(
                    width: double.infinity,
                    height: 120,
                    decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey[300]!)),
                    child: selectedImagePath.isEmpty
                        ? const Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.add_a_photo, color: Colors.grey), Text('Pilih Foto', style: TextStyle(fontSize: 12, color: Colors.grey))])
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: selectedImagePath.startsWith('http') 
                                ? Image.network(selectedImagePath, fit: BoxFit.cover)
                                : kIsWeb
                                    ? Image.network(selectedImagePath, fit: BoxFit.cover)
                                    : Image.file(File(selectedImagePath), fit: BoxFit.cover),
                          ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Judul Program')),
                TextField(controller: descController, decoration: const InputDecoration(labelText: 'Deskripsi singkat')),
                TextField(controller: targetController, decoration: const InputDecoration(labelText: 'Target Dana', prefixText: 'Rp '), keyboardType: TextInputType.number),
                TextField(controller: collectedController, decoration: const InputDecoration(labelText: 'Dana Terkumpul', prefixText: 'Rp '), keyboardType: TextInputType.number),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () async {
                if (titleController.text.isEmpty || selectedImagePath.isEmpty) return;
                final newItem = ProgramModel(
                  id: item?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                  title: titleController.text,
                  description: descController.text,
                  category: 'Sosial',
                  imageUrl: selectedImagePath,
                  targetAmount: double.tryParse(targetController.text) ?? 50000000,
                  collectedAmount: double.tryParse(collectedController.text) ?? 0,
                  icon: Icons.volunteer_activism,
                );
                if (item == null) await _programService.addProgram(newItem);
                else await _programService.updateProgram(newItem);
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
      appBar: AppBar(title: const Text('Kelola Program Sosial'), backgroundColor: const Color(0xFF1B5E20), foregroundColor: Colors.white, elevation: 0),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _list.isEmpty
              ? const Center(child: Text('Belum ada program sosial.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _list.length,
                  itemBuilder: (context, index) {
                    final item = _list[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: item.imageUrl.startsWith('http')
                              ? Image.network(item.imageUrl, width: 50, height: 50, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.broken_image))
                              : kIsWeb
                                  ? Image.network(item.imageUrl, width: 50, height: 50, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.broken_image))
                                  : Image.file(File(item.imageUrl), width: 50, height: 50, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.broken_image)),
                        ),
                        title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('Target: Rp ${item.targetAmount.toInt()}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _showDialog(item: item)),
                            IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () async {
                               await _programService.deleteProgram(item.id);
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
