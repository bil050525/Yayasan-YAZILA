import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../models/kajian_model.dart';
import '../../services/kajian_service.dart';

class ManageKajianScreen extends StatefulWidget {
  const ManageKajianScreen({super.key});

  @override
  State<ManageKajianScreen> createState() => _ManageKajianScreenState();
}

class _ManageKajianScreenState extends State<ManageKajianScreen> {
  final KajianService _kajianService = KajianService();
  List<KajianModel> _kajianList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadKajian();
  }

  Future<void> _loadKajian() async {
    setState(() => _isLoading = true);
    final data = await _kajianService.getKajian();
    setState(() {
      _kajianList = data;
      _isLoading = false;
    });
  }

  void _showKajianDialog({KajianModel? kajian}) {
    final titleController = TextEditingController(text: kajian?.title ?? '');
    final speakerController = TextEditingController(text: kajian?.speaker ?? '');
    final videoIdController = TextEditingController(text: kajian?.videoId ?? '');
    String selectedCategory = kajian?.category ?? 'Aqidah';
    bool isHero = kajian?.isHero ?? false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(kajian == null ? 'Tambah Kajian Video' : 'Edit Kajian'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Judul Kajian'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: speakerController,
                  decoration: const InputDecoration(labelText: 'Nama Pemateri'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: videoIdController,
                  decoration: const InputDecoration(
                    labelText: 'YouTube Video ID',
                    hintText: 'Contoh: EngW7tLk6R8',
                    helperText: 'Hanya ID video (setelah v=)',
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  decoration: const InputDecoration(labelText: 'Kategori'),
                  items: ['Aqidah', 'Fiqih', 'Tanya Jawab', 'Kegiatan Santri', 'Umum']
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (val) => setDialogState(() => selectedCategory = val!),
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  title: const Text('Jadikan Video Utama', style: TextStyle(fontSize: 14)),
                  subtitle: const Text('Tampil besar di bagian atas', style: TextStyle(fontSize: 12)),
                  value: isHero,
                  onChanged: (val) => setDialogState(() => isHero = val),
                  contentPadding: EdgeInsets.zero,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () async {
                if (titleController.text.isEmpty || videoIdController.text.isEmpty) return;

                final newKajian = KajianModel(
                  id: kajian?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                  title: titleController.text,
                  speaker: speakerController.text,
                  videoId: videoIdController.text,
                  category: selectedCategory,
                  date: kajian?.date ?? 'Baru saja',
                  isHero: isHero,
                );

                if (kajian == null) {
                  await _kajianService.addKajian(newKajian);
                } else {
                  await _kajianService.updateKajian(newKajian);
                }

                if (mounted) {
                  Navigator.pop(context);
                  _loadKajian();
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteKajian(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Kajian?'),
        content: const Text('Video ini akan dihapus dari daftar.'),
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
      await _kajianService.deleteKajian(id);
      _loadKajian();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Kajian Video'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _kajianList.isEmpty
              ? const Center(child: Text('Belum ada video kajian.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _kajianList.length,
                  itemBuilder: (context, index) {
                    final kajian = _kajianList[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: Image.network(
                            kajian.imageUrl,
                            width: 60,
                            height: 40,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(Icons.video_library),
                          ),
                        ),
                        title: Text(kajian.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        subtitle: Text('${kajian.speaker} • ${kajian.category}', style: const TextStyle(fontSize: 11)),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (kajian.isHero) const Icon(Icons.star, color: Colors.orange, size: 20),
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue, size: 20),
                              onPressed: () => _showKajianDialog(kajian: kajian),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                              onPressed: () => _deleteKajian(kajian.id),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showKajianDialog(),
        backgroundColor: Colors.red,
        child: const Icon(Icons.video_call, color: Colors.white),
      ),
    );
  }
}
