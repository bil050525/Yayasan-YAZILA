import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import 'manage_news_screen.dart';
import 'manage_programs_screen.dart';
import 'manage_doa_screen.dart';
import 'manage_kajian_screen.dart';
import 'manage_jadwal_screen.dart';
import 'manage_buletin_screen.dart';

import 'package:shared_preferences/shared_preferences.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  Future<void> _changePin(BuildContext context) async {
    final pinController = TextEditingController();
    final prefs = await SharedPreferences.getInstance();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ubah PIN Dashboard'),
        content: TextField(
          controller: pinController,
          decoration: const InputDecoration(
            labelText: 'Masukkan PIN Baru (6 digit)',
            hintText: 'Contoh: 654321',
          ),
          keyboardType: TextInputType.number,
          maxLength: 6,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              if (pinController.text.length == 6) {
                await prefs.setString('admin_pin_code', pinController.text);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('PIN Berhasil Diperbarui')),
                  );
                }
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Dashboard Pengurus', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.password_rounded, color: Colors.white),
            onPressed: () => _changePin(context),
            tooltip: 'Ubah PIN',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Selamat Datang Admin 👋',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Kelola konten aplikasi dan data yayasan di sini.',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.75,
              ),
              delegate: SliverChildListDelegate([
                _adminCard(
                  context,
                  'Kelola Berita',
                  'Update artikel & info',
                  Icons.newspaper_rounded,
                  Colors.blue,
                  () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageNewsScreen())),
                ),
                _adminCard(
                  context,
                  'Kelola Program',
                  'Update donasi & program',
                  Icons.volunteer_activism_rounded,
                  Colors.green,
                  () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageProgramsScreen())),
                ),
                _adminCard(
                  context,
                  'Kelola Kajian',
                  'Update video kajian',
                  Icons.video_library_rounded,
                  Colors.red,
                  () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageKajianScreen())),
                ),
                _adminCard(
                  context,
                  'Data Santri',
                  'Database & Akademik',
                  Icons.school_rounded,
                  Colors.orange,
                  () {},
                ),
                _adminCard(
                  context,
                  'Kelola Doa',
                  'Update doa harian',
                  Icons.menu_book_rounded,
                  const Color(0xFF2E7D32),
                  () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageDoaScreen())),
                ),
                _adminCard(
                  context,
                  'Jadwal Kajian',
                  'Update agenda dakwah',
                  Icons.event_note_rounded,
                  const Color(0xFF1B5E20),
                  () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageJadwalScreen())),
                ),
                _adminCard(
                  context,
                  'Laporan Kas',
                  'Transparansi Dana',
                  Icons.account_balance_wallet_rounded,
                  Colors.purple,
                  () {},
                ),
                _adminCard(
                  context,
                  'Buletin Islami',
                  'Update artikel dakwah',
                  Icons.article_rounded,
                  const Color(0xFF1B5E20),
                  () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageBuletinScreen())),
                ),
              ]),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }

  Widget _adminCard(BuildContext context, String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return Container(
      decoration: AppTheme.premiumShadowDecoration(context),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 28, color: color),
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey[500], fontSize: 9),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
