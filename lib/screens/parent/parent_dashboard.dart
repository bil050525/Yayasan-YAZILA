import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import '../../core/app_theme.dart';
import 'student_grades_screen.dart';
import 'academic_calendar_screen.dart';
import 'announcements_screen.dart';
import 'chat_screen.dart';
import '../auth/login_screen.dart';

class ParentDashboard extends StatefulWidget {
  const ParentDashboard({super.key});

  @override
  State<ParentDashboard> createState() => _ParentDashboardState();
}

class _ParentDashboardState extends State<ParentDashboard> {
  int _currentIndex = 0;
  String localNis = "";
  String localNama = "Memuat data...";
  String statusHadir = "...";
  String waktuHadir = "...";
  String statusSpp = "...";
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    muatSesiDanDataServer();
  }

  Future<void> muatSesiDanDataServer() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    
    // 1. Ambil data dari penyimpanan lokal
    setState(() {
      localNis = prefs.getString('nis') ?? "";
      localNama = prefs.getString('nama_siswa') ?? "Wali Murid";
    });

    if (localNis.isEmpty) return;

    // 2. Ambil data kehadiran & SPP terbaru dari server MySQL
    final url = Uri.parse("http://localhost:5000/dashboard-info/$localNis");
    try {
      final response = await http.get(url).timeout(const Duration(seconds: 3));
      if (response.statusCode == 200) {
        final resData = jsonDecode(response.body)['data'];
        setState(() {
          statusHadir = resData['status_hadir'];
          waktuHadir = resData['waktu_hadir'] != "-" ? "Pukul ${resData['waktu_hadir']} WIB" : "-";
          statusSpp = resData['status_spp'];
          isLoading = false;
        });
      }
    } catch (e) {
      print("Error memuat info dashboard: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _buildMainHome(context),
          const ChatScreen(),
          _buildParentProfileTab(context),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: const Color(0xFF1B5E20),
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Beranda'),
          BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline), label: 'Pesan'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profil'),
        ],
      ),
    );
  }

  Widget _buildMainHome(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // 1. Header & Profil Melayang
          _buildHeaderAndProfile(),
          
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                
                // 2. Ringkasan Cepat (Highlight Row)
                _buildHighlightRow(),
                const SizedBox(height: 32),
                
                // 3. Jadwal Hari Ini (Modern Vertical Timeline)
                const Text('Jadwal Pelajaran Hari Ini', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                _buildTimelineSchedule(),
                const SizedBox(height: 32),
                
                // 4. Menu Layanan Akademik (Grid Menu)
                const Text('Layanan Akademik', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                _buildAcademicGrid(context),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderAndProfile() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Latar Belakang Hijau Lengkung
        Container(
          width: double.infinity,
          height: 220,
          padding: const EdgeInsets.fromLTRB(24, 60, 24, 0),
          decoration: const BoxDecoration(
            color: Color(0xFF1B5E20),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(40),
              bottomRight: Radius.circular(40),
            ),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Selamat Datang,', style: TextStyle(color: Colors.white70, fontSize: 14)),
              Text('Bapak/Ibu Wali Murid', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        
        // Kartu Profil (Floating Card)
        Positioned(
          top: 140, // Berada tepat di batas warna hijau dan putih
          left: 24,
          right: 24,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    'https://images.unsplash.com/photo-1595152772835-219674b2a8a6?auto=format&fit=crop&q=80&w=150', // Pasfoto placeholder
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(localNama, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black87)),
                      const SizedBox(height: 4),
                      Text('NIS: $localNis', style: const TextStyle(color: Colors.grey, fontSize: 13)),
                      const Text('Kelas 7A - SMPIT', style: TextStyle(color: Colors.grey, fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        
        // Memberikan ruang kosong agar widget di bawah stack tidak tertutup kartu
        const SizedBox(height: 240), 
      ],
    );
  }

  Widget _buildHighlightRow() {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.green.withOpacity(0.1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.fingerprint, color: Colors.green[700], size: 20),
                    const SizedBox(width: 8),
                    const Text('Status Hari Ini', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
                const SizedBox(height: 12),
                Text(statusHadir, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: statusHadir == 'Hadir' ? Colors.green[700] : Colors.red[700])),
                Text(waktuHadir, style: const TextStyle(fontSize: 10, color: Colors.grey)),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.orange.withOpacity(0.1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.account_balance_wallet, color: Colors.orange[700], size: 20),
                    const SizedBox(width: 8),
                    const Text('Tagihan SPP', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
                const SizedBox(height: 12),
                Text(statusSpp, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: statusSpp == 'Lunas' ? Colors.orange[700] : Colors.red[700])),
                const Text('Bulan Ini', style: TextStyle(fontSize: 10, color: Colors.grey)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTimelineSchedule() {
    final schedule = [
      {'time': '07.00 - 08.30', 'subject': 'Tahfidz Al-Qur\'an', 'type': 'core'},
      {'time': '08.30 - 10.00', 'subject': 'Matematika Terapan', 'type': 'core'},
      {'time': '10.00 - 10.30', 'subject': 'Istirahat & Dhuha', 'type': 'break'},
      {'time': '10.30 - 12.00', 'subject': 'Bahasa Arab', 'type': 'core'},
      {'time': '12.00 - 13.00', 'subject': 'ISHOMA', 'type': 'break'},
      {'time': '13.00 - 14.30', 'subject': 'Fiqih Ibadah', 'type': 'core'},
      {'time': '14.30 - 16.10', 'subject': 'Praktikum Komputer Dasar', 'type': 'core'},
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ]
      ),
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        itemCount: schedule.length,
        itemBuilder: (context, index) {
          final item = schedule[index];
          final isBreak = item['type'] == 'break';
          final isLast = index == schedule.length - 1;

          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Waktu
                SizedBox(
                  width: 90,
                  child: Text(
                    item['time']!,
                    style: TextStyle(
                      fontSize: 12, 
                      color: isBreak ? Colors.grey : Colors.black87,
                      fontWeight: isBreak ? FontWeight.normal : FontWeight.bold
                    ),
                  ),
                ),
                
                // Timeline Line & Dot
                Column(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      margin: const EdgeInsets.only(top: 2),
                      decoration: BoxDecoration(
                        color: isBreak ? Colors.grey[300] : const Color(0xFF1B5E20),
                        shape: BoxShape.circle,
                        border: isBreak ? null : Border.all(color: Colors.green[100]!, width: 3),
                      ),
                    ),
                    if (!isLast)
                      Expanded(
                        child: Container(
                          width: 2,
                          color: Colors.grey[200],
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 16),
                
                // Mata Pelajaran
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 24.0),
                    child: Text(
                      item['subject']!,
                      style: TextStyle(
                        fontSize: 14,
                        color: isBreak ? Colors.grey : Colors.black87,
                        fontWeight: isBreak ? FontWeight.w500 : FontWeight.bold,
                        fontStyle: isBreak ? FontStyle.italic : FontStyle.normal,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAcademicGrid(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 3,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 0.9,
      children: [
        _buildGridItem(
          icon: Icons.assessment,
          label: 'Rapor & Nilai',
          color: Colors.blue,
          onTap: () {
            // Implementasi Logika Terminal
            print("==================================================");
            print("[NAVIGASI DASHBOARD] Membuka Rincian Akademik");
            print("Pengguna Aktif    : Habil Akbar (20241220068)");
            print("Tindakan          : Meminta data nilai semester ke server...");
            print("Keterangan        : Membuka antarmuka tabel nilai dan grafik perkembangan.");
            print("==================================================");
            
            Navigator.push(context, MaterialPageRoute(builder: (_) => const StudentGradesScreen()));
          },
        ),
        _buildGridItem(
          icon: Icons.calendar_month,
          label: 'Kalender',
          color: Colors.orange,
          onTap: () {
            print("==================================================");
            print("[NAVIGASI DASHBOARD] Membuka Kalender Akademik");
            print("Pengguna Aktif    : Habil Akbar (20241220068)");
            print("Tindakan          : Meminta data jadwal kalender ke server...");
            print("==================================================");
            
            Navigator.push(context, MaterialPageRoute(builder: (_) => const AcademicCalendarScreen()));
          },
        ),
        _buildGridItem(
          icon: Icons.campaign,
          label: 'Pengumuman',
          color: Colors.purple,
          onTap: () {
            print("==================================================");
            print("[NAVIGASI DASHBOARD] Membuka Surat Pengumuman");
            print("Pengguna Aktif    : Habil Akbar (20241220068)");
            print("Tindakan          : Meminta data surat terbaru ke server...");
            print("==================================================");
            
            Navigator.push(context, MaterialPageRoute(builder: (_) => const AnnouncementsScreen()));
          },
        ),
      ],
    );
  }

  Widget _buildGridItem({required IconData icon, required String label, required Color color, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 12),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildParentProfileTab(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // 1. Header Profil Sederhana (Dengan latar hijau bulat khas yayasan)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 70, 24, 40),
            decoration: const BoxDecoration(
              color: Color(0xFF1B5E20), // Hijau Yayasan
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(36),
                bottomRight: Radius.circular(36),
              ),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: ClipOval(
                    child: Image.network(
                      'https://images.unsplash.com/photo-1595152772835-219674b2a8a6?auto=format&fit=crop&q=80&w=150', // Pasfoto placeholder
                      width: 100,
                      height: 100,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  localNama,
                  style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'NIS: $localNis',
                    style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // 2. Menu Pengaturan Dasar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pengaturan Akun',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black54),
                ),
                const SizedBox(height: 12),
                
                // Item: Ubah Kata Sandi
                _buildSettingsItem(
                  icon: Icons.lock_outline,
                  title: 'Ubah Kata Sandi',
                  subtitle: 'Perbarui kata sandi akun wali murid',
                  color: Colors.blue,
                  onTap: () {
                    print("==================================================");
                    print("[AKSI PROFIL] Membuka formulir Ubah Kata Sandi");
                    print("NIS Siswa         : $localNis");
                    print("==================================================");
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Fitur Ubah Kata Sandi akan segera hadir.')),
                    );
                  },
                ),
                
                // Item: Bantuan & Dukungan (WhatsApp Admin)
                _buildSettingsItem(
                  icon: Icons.help_outline,
                  title: 'Bantuan & Dukungan',
                  subtitle: 'Hubungi WhatsApp Wali Kelas / Admin',
                  color: Colors.teal,
                  onTap: () async {
                    print("==================================================");
                    print("[AKSI PROFIL] Mengarahkan ke Bantuan & Dukungan");
                    print("NIS Siswa         : $localNis");
                    print("Tindakan          : Menghubungi Admin Yayasan via WA...");
                    print("==================================================");
                    
                    final Uri waUrl = Uri.parse("https://wa.me/6281234567890?text=Assalamualaikum%20Wali%20Kelas%20Zainul%20Ilah");
                    try {
                      if (await canLaunchUrl(waUrl)) {
                        await launchUrl(waUrl, mode: LaunchMode.externalApplication);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Tidak dapat membuka WhatsApp.')),
                        );
                      }
                    } catch (e) {
                      print("Error WhatsApp: $e");
                    }
                  },
                ),
                
                // Item: Kebijakan Privasi
                _buildSettingsItem(
                  icon: Icons.description_outlined,
                  title: 'Kebijakan Privasi',
                  subtitle: 'Ketentuan dan privasi data aplikasi',
                  color: Colors.indigo,
                  onTap: () {
                    print("==================================================");
                    print("[AKSI PROFIL] Membuka Kebijakan Privasi");
                    print("==================================================");
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Kebijakan Privasi: Data Anda dijamin kerahasiaannya oleh Yayasan.')),
                    );
                  },
                ),
                
                const SizedBox(height: 40),
                
                // 3. Tombol Keluar / Logout
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red[800],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 2,
                    ),
                    onPressed: () async {
                      print("==================================================");
                      print("[PROSES LOGOUT] Menghapus Sesi Pengguna...");
                      print("NIS Keluar       : $localNis");
                      print("Nama Keluar      : $localNama");
                      print("Tindakan         : Membersihkan SharedPreferences...");
                      
                      final SharedPreferences prefs = await SharedPreferences.getInstance();
                      await prefs.remove('isLoggedIn');
                      await prefs.remove('nis');
                      await prefs.remove('nama_siswa');
                      
                      print("[PROSES LOGOUT] Berhasil bersih. Mengalihkan ke Halaman Login...");
                      print("==================================================");
                      
                      if (context.mounted) {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (_) => const LoginScreen()),
                          (route) => false,
                        );
                      }
                    },
                    icon: const Icon(Icons.logout),
                    label: const Text('Keluar dari Akun', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.withOpacity(0.15)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        subtitle: Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }
}
