import 'package:flutter/material.dart';
import 'donation/donation_screen.dart';
import '../models/program_model.dart';

class SocialScreen extends StatefulWidget {
  const SocialScreen({super.key});

  @override
  State<SocialScreen> createState() => _SocialScreenState();
}

class _SocialScreenState extends State<SocialScreen> {
  // Data simulasi program sosial
  final List<Map<String, dynamic>> programSosial = [
    {
      "judul": "Santunan Yatim Piatu Rutin",
      "deskripsi": "Penyaluran dana santunan bulanan untuk 50 anak yatim binaan yayasan.",
      "tanggal": "25 Mei 2026",
      "status": "Sedang Berjalan",
      "ikon": Icons.volunteer_activism
    },
    {
      "judul": "Bantuan Sembako Dhuafa",
      "deskripsi": "Pembagian paket sembako untuk warga kurang mampu di sekitar lingkungan pesantren.",
      "tanggal": "10 Juni 2026",
      "status": "Akan Datang",
      "ikon": Icons.shopping_basket
    },
    {
      "judul": "Tanggap Bencana Banjir",
      "deskripsi": "Penggalangan dana dan penyaluran logistik untuk korban banjir bandang.",
      "tanggal": "Selesai",
      "status": "Selesai",
      "ikon": Icons.water_damage
    }
  ];

  @override
  void initState() {
    super.initState();
    print("==================================================");
    print("[NAVIGASI] Membuka Halaman Program Sosial");
    print("Tindakan   : Memuat daftar kampanye sosial yayasan...");
    print("Status     : Menampilkan antarmuka daftar program.");
    print("==================================================");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("Program Sosial", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: programSosial.length,
        itemBuilder: (context, index) {
          final item = programSosial[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Ikon Program
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1B5E20).withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(item['ikon'] as IconData, color: const Color(0xFF1B5E20), size: 30),
                  ),
                  const SizedBox(width: 16),
                  
                  // Detail Program
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['judul'] as String,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item['deskripsi'] as String,
                          style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                        ),
                        const SizedBox(height: 12),
                        
                        // Status & Tanggal
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              item['tanggal'] as String,
                              style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w500),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: item['status'] == 'Selesai' ? Colors.grey[300] : Colors.green[100],
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                item['status'] as String,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: item['status'] == 'Selesai' ? Colors.grey[700] : const Color(0xFF1B5E20),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        
                        // Tombol Aksi
                        SizedBox(
                          width: double.infinity,
                          height: 40,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              print("==================================================");
                              print("[AKSI SOSIAL] Tombol 'Ikut Donasi' Ditekan");
                              print("Target Program   : ${item['judul']}");
                              print("Tindakan         : Mengarahkan ke Form Donasi...");
                              print("==================================================");

                              // Membuat objek ProgramModel dummy untuk halaman donasi
                              final program = ProgramModel(
                                id: index.toString(),
                                title: item['judul'] as String,
                                description: item['deskripsi'] as String,
                                category: 'Sosial',
                                imageUrl: 'https://picsum.photos/seed/${item['judul']}/600/400',
                                targetAmount: 100000000,
                                collectedAmount: 0,
                                icon: item['ikon'] as IconData,
                              );

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => DonationScreen(program: program),
                                ),
                              );
                            },
                            icon: const Icon(Icons.volunteer_activism, size: 18),
                            label: const Text("Ikut Donasi", style: TextStyle(fontWeight: FontWeight.bold)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1B5E20),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
