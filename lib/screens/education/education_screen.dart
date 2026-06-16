import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../home/ppdb_form_screen.dart';
import 'school_detail_screen.dart';

class EducationScreen extends StatelessWidget {
  const EducationScreen({super.key});

  final List<Map<String, dynamic>> _schools = const [
    {
      'id': 'tk',
      'name': 'TK Islam Zainul Ilah',
      'description': 'Membentuk karakter Islami sejak dini dengan metode belajar sambil bermain.',
      'image': 'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?auto=format&fit=crop&q=80&w=400',
      'icon': Icons.child_care,
      'color': Colors.orange,
    },
    {
      'id': 'sdit',
      'name': 'SDIT Zainul Ilah',
      'description': 'Pendidikan dasar terpadu memadukan kurikulum nasional dan Diniyah.',
      'image': 'https://images.unsplash.com/photo-1503676260728-1c00da094a0b?auto=format&fit=crop&q=80&w=400',
      'icon': Icons.backpack,
      'color': Colors.green,
    },
    {
      'id': 'smpit',
      'name': 'SMPIT Zainul Ilah',
      'description': 'Mencetak generasi rabbani yang unggul dalam akademik dan kepemimpinan.',
      'image': 'https://images.unsplash.com/photo-1577896851231-70ef18881754?auto=format&fit=crop&q=80&w=400',
      'icon': Icons.science,
      'color': Colors.blue,
    },
    {
      'id': 'ma',
      'name': 'MA Zainul Ilah',
      'description': 'Pendidikan tingkat menengah atas dengan pendalaman kitab kuning dan sains.',
      'image': 'https://images.unsplash.com/photo-1523050854058-8df90110c9f1?auto=format&fit=crop&q=80&w=400',
      'icon': Icons.school,
      'color': Colors.purple,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: CustomScrollView(
        slivers: [
          // 1. Header Dinamis (SliverAppBar)
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: const Color(0xFF1B5E20),
            iconTheme: const IconThemeData(color: Colors.white),
            flexibleSpace: FlexibleSpaceBar(
              title: const Text('Lembaga Pendidikan Kami', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    'https://images.unsplash.com/photo-1541829070764-84a7d30dd3f3?auto=format&fit=crop&q=80&w=800', // Foto gedung/udara
                    fit: BoxFit.cover,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.black.withOpacity(0.2), Colors.black.withOpacity(0.8)],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),
                _buildPublicShowcase(context),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPublicShowcase(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Katalog Sekolah',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              TextButton.icon(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const PpdbFormScreen()));
                },
                icon: const Icon(Icons.app_registration, size: 18),
                label: const Text('PPDB'),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.orange[700],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // 2. Daftar Kartu Sekolah (Modern Horizontal Cards)
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _schools.length,
            itemBuilder: (context, index) {
              final school = _schools[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: AppTheme.premiumShadowDecoration(context).copyWith(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      // 4. Implementasi Logika Terminal
                      print("--------------------------------------------------");
                      print("[AKSI PENGGUNA] Membuka Profil Sekolah");
                      print("Lembaga yang dipilih : ${school['name']}");
                      print("Status Akreditasi    : A");
                      print("Arah Navigasi        : Memuat halaman SchoolDetailScreen()");
                      print("--------------------------------------------------");
                      
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => SchoolDetailScreen(schoolData: school),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Bagian Kiri: Gambar Thumbnail
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              school['image'],
                              width: 100,
                              height: 100,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Container(
                                width: 100,
                                height: 100,
                                color: Colors.grey[200],
                                child: Icon(school['icon'], size: 40, color: school['color']),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          
                          // Bagian Kanan: Informasi
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        school['name'],
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    // 3. Sentuhan Ekstra: Pita/Badge Pendaftaran Buka
                                    if (index < 2) // Simulasi pendaftaran buka untuk TK dan SDIT
                                      Container(
                                        margin: const EdgeInsets.only(left: 4),
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: Colors.orange[700],
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: const Text('Buka', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Akreditasi A',
                                  style: TextStyle(color: Colors.green[700], fontSize: 11, fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  school['description'],
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Colors.grey, fontSize: 11, height: 1.4),
                                ),
                                const SizedBox(height: 8),
                                
                                // 3. Tombol Aksi di Pojok
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Text(
                                      'Lihat Profil & Fasilitas',
                                      style: TextStyle(color: Theme.of(context).primaryColor, fontSize: 11, fontWeight: FontWeight.w600),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(Icons.arrow_forward, size: 14, color: Theme.of(context).primaryColor),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
