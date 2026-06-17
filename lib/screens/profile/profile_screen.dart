import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../admin/admin_dashboard.dart';
import '../admin/pin_auth_screen.dart';
import 'info_detail_screen.dart';
import 'notification_settings_screen.dart';
import '../../core/app_theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tentang Kami'),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(context),
            const SizedBox(height: 24),
            _buildMenuSection(context),
            const SizedBox(height: 32),
            _buildContactSection(context),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.symmetric(vertical: 32),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.4 : 0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Image.asset(
            'assets/images/logo.png',
            height: 120,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 16),
          Text(
            'Yayasan Zainul Ilah',
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF1B5E20),
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Text(
            'Membangun Umat Melalui Pendidikan & Sosial',
            style: TextStyle(color: Colors.grey, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuSection(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('PENGATURAN APLIKASI', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
          const SizedBox(height: 8),
          _buildMenuItem(
            Icons.dark_mode_outlined, 
            'Mode Gelap', 
            () => themeProvider.toggleTheme(),
            trailing: Switch(
              value: themeProvider.isDarkMode,
              onChanged: (value) => themeProvider.toggleTheme(),
            ),
          ),
          const SizedBox(height: 16),
          const Text('TENTANG LEMBAGA', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
          const SizedBox(height: 8),
          _buildMenuItem(Icons.history, 'Sejarah Yayasan', () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const InfoDetailScreen(
              title: 'Sejarah Yayasan',
              sections: [
                {
                  'heading': 'Awal Mula',
                  'content': 'Yayasan Zainul Ilah didirikan pada tahun 2010 oleh para tokoh agama di Pamekasan dengan visi untuk memajukan pendidikan Islam dan kesejahteraan sosial umat di Madura.'
                },
                {
                  'heading': 'Perkembangan',
                  'content': 'Dimulai dari sebuah musholla kecil, kini Yayasan Zainul Ilah telah mengelola berbagai lembaga pendidikan formal mulai dari TK hingga SMK, serta berbagai program pemberdayaan ekonomi umat.'
                }
              ],
            )));
          }),
          _buildMenuItem(Icons.verified_user_outlined, 'Visi & Misi', () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const InfoDetailScreen(
              title: 'Visi & Misi',
              sections: [
                {
                  'heading': 'Visi Kami',
                  'content': 'Menjadi lembaga pendidikan dan sosial Islam terkemuka yang melahirkan generasi berakhlakul karimah, cerdas, dan mandiri.'
                },
                {
                  'heading': 'Misi Kami',
                  'content': '1. Menyelenggarakan pendidikan berkualitas berbasis nilai-nilai Islam.\n2. Memberdayakan ekonomi masyarakat melalui program sosial berkelanjutan.\n3. Mewujudkan tata kelola yayasan yang transparan dan akuntabel.'
                }
              ],
            )));
          }),
          _buildMenuItem(Icons.notifications_outlined, 'Notifikasi', () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationSettingsScreen()));
          }),
          _buildMenuItem(Icons.help_outline, 'Pusat Bantuan', () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const InfoDetailScreen(
              title: 'Pusat Bantuan',
              sections: [
                {
                  'heading': 'Hubungi Kami',
                  'content': 'Jika Anda memiliki pertanyaan mengenai program yayasan, silakan hubungi tim kami melalui WhatsApp di +62 877-4767-9594 atau kunjungi kantor kami.'
                },
                {
                  'heading': 'Waktu Operasional',
                  'content': 'Senin - Sabtu: 08:00 - 16:00 WIB\nMinggu: Tutup'
                }
              ],
            )));
          }),
          _buildMenuItem(Icons.info_outline, 'Versi Aplikasi (v1.0.0)', () {
            showAboutDialog(
              context: context,
              applicationName: 'Yayasan Zainul Ilah',
              applicationVersion: '1.0.0',
              applicationIcon: const Icon(Icons.mosque, size: 40, color: Color(0xFF1B5E20)),
              children: const [
                Text('Aplikasi resmi Yayasan Zainul Ilah untuk mempermudah akses pendidikan dan donasi.'),
              ],
            );
          }),
          const SizedBox(height: 24),
          const Text('MENU PENGURUS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
          const SizedBox(height: 8),
          _buildMenuItem(
            Icons.admin_panel_settings_outlined, 
            'Dashboard Pengurus', 
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PinAuthScreen())),
            color: Colors.blue[800],
          ),
        ],
      ),
    );
  }

  Widget _buildContactSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('HUBUNGI KAMI', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: AppTheme.premiumShadowDecoration(context),
            child: const Column(
              children: [
                _ContactItem(Icons.location_on_outlined, 'Sumber Papan I, Larangan Badung, Kec. Palengaan'),
                Divider(height: 24),
                _ContactItem(Icons.phone_outlined, '+62 877-4767-9594'),
                Divider(height: 24),
                _ContactItem(Icons.email_outlined, 'info@zainulilah.or.id'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, VoidCallback onTap, {Widget? trailing, Color? color}) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.withOpacity(0.1))),
      child: ListTile(
        leading: Icon(icon, color: color ?? const Color(0xFF1B5E20)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        trailing: trailing ?? const Icon(Icons.chevron_right, size: 20),
        onTap: onTap,
      ),
    );
  }
}

class _ContactItem extends StatelessWidget {
  final IconData icon;
  final String text;
  const _ContactItem(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.green[700]),
        const SizedBox(width: 16),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
      ],
    );
  }
}
