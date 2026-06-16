import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/data_provider.dart';
import '../../models/news_model.dart';
import '../../core/app_theme.dart';

class ManageNewsScreen extends StatefulWidget {
  const ManageNewsScreen({super.key});

  @override
  State<ManageNewsScreen> createState() => _ManageNewsScreenState();
}

class _ManageNewsScreenState extends State<ManageNewsScreen> {
  final ImagePicker _picker = ImagePicker();

  @override
  Widget build(BuildContext context) {
    final newsProvider = Provider.of<DataProvider>(context);
    final newsList = newsProvider.newsList;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Kelola Berita'),
        elevation: 0,
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
      ),
      body: newsList.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: newsList.length,
              itemBuilder: (context, index) {
                final news = newsList[index];
                return _buildNewsCard(context, news, newsProvider);
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showNewsForm(context),
        backgroundColor: const Color(0xFF1B5E20),
        icon: const Icon(Icons.add_circle_outline, color: Colors.white),
        label: const Text('Berita Baru', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.newspaper, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'Belum ada berita',
            style: TextStyle(fontSize: 18, color: Colors.grey[600], fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text('Klik tombol + untuk menambah berita', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildNewsCard(BuildContext context, NewsModel news, DataProvider provider) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: AppTheme.premiumShadowDecoration(context),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onLongPress: () => _showDeleteConfirmation(context, news, provider),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: news.imageUrl.startsWith('http')
                        ? Image.network(news.imageUrl, width: 80, height: 80, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _errorIcon())
                        : kIsWeb
                            ? Image.network(news.imageUrl, width: 80, height: 80, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _errorIcon())
                            : Image.file(File(news.imageUrl), width: 80, height: 80, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _errorIcon()),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(news.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 4),
                        Text(news.date, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _actionIcon(Icons.edit_outlined, Colors.blue, () => _showNewsForm(context, news: news)),
                            const SizedBox(width: 12),
                            _actionIcon(Icons.delete_outline, Colors.red, () => _showDeleteConfirmation(context, news, provider)),
                          ],
                        )
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _errorIcon() => Container(width: 80, height: 80, color: Colors.grey[200], child: const Icon(Icons.broken_image, color: Colors.grey));

  Widget _actionIcon(IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
        child: Icon(icon, color: color, size: 20),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, NewsModel news, DataProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Berita?'),
        content: Text('Apakah Anda yakin ingin menghapus berita "${news.title}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          TextButton(
            onPressed: () {
              provider.deleteNews(news.id);
              Navigator.pop(context);
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showNewsForm(BuildContext context, {NewsModel? news}) {
    final isEdit = news != null;
    final titleController = TextEditingController(text: news?.title ?? '');
    final contentController = TextEditingController(text: news?.content ?? '');
    final authorController = TextEditingController(text: news?.author ?? 'Admin Yayasan');
    String selectedImagePath = news?.imageUrl ?? '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32))),
          padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(context).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)))),
                const SizedBox(height: 24),
                Text(isEdit ? 'Ubah Berita' : 'Buat Berita Baru', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 32),
                
                _buildInputLabel('Foto Berita'),
                InkWell(
                  onTap: () async {
                    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
                    if (image != null) {
                      setModalState(() => selectedImagePath = image.path);
                    }
                  },
                  child: Container(
                    width: double.infinity,
                    height: 150,
                    decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.grey[300]!)),
                    child: selectedImagePath.isEmpty
                        ? const Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.add_a_photo, size: 40, color: Colors.grey), Text('Pilih Foto dari Galeri', style: TextStyle(color: Colors.grey))])
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(15),
                            child: selectedImagePath.startsWith('http') 
                                ? Image.network(selectedImagePath, fit: BoxFit.cover)
                                : kIsWeb
                                    ? Image.network(selectedImagePath, fit: BoxFit.cover)
                                    : Image.file(File(selectedImagePath), fit: BoxFit.cover),
                          ),
                  ),
                ),
                const SizedBox(height: 20),
                
                _buildInputLabel('Judul Berita'),
                TextField(controller: titleController, decoration: _inputDecoration('Contoh: Kegiatan Bakti Sosial...')),
                const SizedBox(height: 20),
                
                _buildInputLabel('Isi Berita'),
                TextField(controller: contentController, maxLines: 5, decoration: _inputDecoration('Tuliskan detail berita di sini...')),
                const SizedBox(height: 20),
                
                _buildInputLabel('Penulis'),
                TextField(controller: authorController, decoration: _inputDecoration('Nama Penulis / Tim')),
                const SizedBox(height: 40),
                
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: () {
                      if (titleController.text.isEmpty || contentController.text.isEmpty || selectedImagePath.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Harap isi semua bidang termasuk foto')));
                        return;
                      }

                      final newsData = NewsModel(
                        id: isEdit ? news.id : DateTime.now().millisecondsSinceEpoch.toString(),
                        title: titleController.text,
                        content: contentController.text,
                        author: authorController.text,
                        date: isEdit ? news.date : DateFormat('dd MMMM yyyy', 'id_ID').format(DateTime.now()),
                        imageUrl: selectedImagePath,
                      );

                      final provider = Provider.of<DataProvider>(context, listen: false);
                      if (isEdit) provider.updateNews(news.id, newsData);
                      else provider.addNews(newsData);

                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B5E20), foregroundColor: Colors.white),
                    child: Text(isEdit ? 'SIMPAN PERUBAHAN' : 'TERBITKAN BERITA'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputLabel(String label) {
    return Padding(padding: const EdgeInsets.only(bottom: 8.0), child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)));
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(hintText: hint, filled: true, fillColor: Colors.grey[50], border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none));
  }
}
