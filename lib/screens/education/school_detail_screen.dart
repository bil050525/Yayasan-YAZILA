import 'package:flutter/material.dart';

class SchoolDetailScreen extends StatelessWidget {
  final Map<String, dynamic> schoolData;

  const SchoolDetailScreen({super.key, required this.schoolData});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        body: CustomScrollView(
          slivers: [
            // 1. Hero Image (Gambar Utama yang Elegan)
            SliverAppBar(
              expandedHeight: 280, // Ditinggikan agar lebih dramatis
              pinned: true,
              backgroundColor: const Color(0xFF1B5E20),
              iconTheme: const IconThemeData(color: Colors.white),
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsets.only(left: 72, bottom: 60), // Menghindari tabrakan dengan TabBar
                title: Text(
                  schoolData['name'], 
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16)
                ),
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      schoolData['image'],
                      fit: BoxFit.cover,
                    ),
                    // Visual Edgy: Gradasi hitam pekat
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withOpacity(0.1), 
                            Colors.black.withOpacity(0.9)
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // 2. Tab Menu Konten (Fasilitas vs. Ekstrakurikuler)
              bottom: const TabBar(
                indicatorColor: Colors.orange,
                indicatorWeight: 4,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white60,
                tabs: [
                  Tab(text: 'Fasilitas'),
                  Tab(text: 'Ekstrakurikuler'),
                ],
              ),
            ),
            
            // Konten Tab
            SliverFillRemaining(
              child: TabBarView(
                children: [
                  _buildFasilitasTab(context),
                  _buildEkstraTab(context),
                ],
              ),
            ),
          ],
        ),
        
        // 5. Tombol Aksi Melayang (Floating Action Button)
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Formulir PPDB ${schoolData['name']} segera hadir!')),
            );
          },
          backgroundColor: Colors.orange[700],
          icon: const Icon(Icons.app_registration, color: Colors.white),
          label: const Text('Daftar Sekarang', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  // 3. Galeri Fasilitas (Gaya Grid Modern)
  Widget _buildFasilitasTab(BuildContext context) {
    final fasilitas = [
      {'name': 'Lab. Komputer', 'image': 'https://images.unsplash.com/photo-1531482615713-2afd69097998?auto=format&fit=crop&q=80&w=400'},
      {'name': 'Masjid Jami\'', 'image': 'https://images.unsplash.com/photo-1584551246679-0daf3d275d0f?auto=format&fit=crop&q=80&w=400'},
      {'name': 'Perpustakaan Digital', 'image': 'https://images.unsplash.com/photo-1568667256549-094345857637?auto=format&fit=crop&q=80&w=400'},
      {'name': 'Ruang Kelas AC', 'image': 'https://images.unsplash.com/photo-1577896851231-70ef18881754?auto=format&fit=crop&q=80&w=400'},
      {'name': 'Lapangan Basket', 'image': 'https://images.unsplash.com/photo-1505666287802-931dc83948e9?auto=format&fit=crop&q=80&w=400'},
      {'name': 'UKS Modern', 'image': 'https://images.unsplash.com/photo-1519494026892-80bbd2d6fd0d?auto=format&fit=crop&q=80&w=400'},
    ];

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.0,
      ),
      itemCount: fasilitas.length,
      itemBuilder: (context, index) {
        final item = fasilitas[index];
        return GestureDetector(
          onTap: () {
            // Logika Terminal untuk pengujian
            print("====================================");
            print("[GALERI SEKOLAH] Menampilkan Detail Gambar");
            print("Fasilitas yang dipilih : ${item['name']}");
            print("Resolusi Gambar        : High-Definition");
            print("Tindakan               : Membuka pop-up layar penuh (Fullscreen Image Viewer)");
            print("====================================");
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  item['image']!,
                  fit: BoxFit.cover,
                ),
                // Sentuhan Premium: Lapisan hitam semi-transparan
                Container(
                  color: Colors.black.withOpacity(0.5),
                ),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Text(
                      item['name']!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // 4. Daftar Ekstrakurikuler (Visual Rapi)
  Widget _buildEkstraTab(BuildContext context) {
    final ekstra = ['Pramuka', 'Tahfidz Qur\'an', 'Robotik', 'Seni Hadrah', 'Olimpiade Sains', 'Karya Ilmiah Remaja'];
    
    return ListView.builder(
      padding: const EdgeInsets.only(top: 16, bottom: 80), // bottom padding untuk FAB
      itemCount: ekstra.length,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              )
            ]
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: Color(0xFF1B5E20), // Latar gelap elegan
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.star, color: Colors.amber, size: 20),
            ),
            title: Text(
              ekstra[index],
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
          ),
        );
      },
    );
  }
}
