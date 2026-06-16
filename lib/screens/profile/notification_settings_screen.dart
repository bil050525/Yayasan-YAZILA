import 'package:flutter/material.dart';
import '../../core/app_theme.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  bool _adzan = true;
  bool _berita = true;
  bool _donasi = true;
  bool _akademik = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(title: const Text('Notifikasi')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildToggle('Pengingat Waktu Sholat', 'Dapatkan notifikasi saat tiba waktu sholat.', _adzan, (v) => setState(() => _adzan = v)),
          _buildToggle('Info Berita Terbaru', 'Notifikasi saat ada berita atau kegiatan baru.', _berita, (v) => setState(() => _berita = v)),
          _buildToggle('Update Program Donasi', 'Dapatkan info perkembangan program sosial.', _donasi, (v) => setState(() => _donasi = v)),
          _buildToggle('Info Akademik', 'Notifikasi nilai, kehadiran, dan pengumuman sekolah.', _akademik, (v) => setState(() => _akademik = v)),
        ],
      ),
    );
  }

  Widget _buildToggle(String title, String subtitle, bool value, Function(bool) onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: AppTheme.premiumShadowDecoration(context),
      child: SwitchListTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        value: value,
        onChanged: onChanged,
        activeColor: const Color(0xFF1B5E20),
      ),
    );
  }
}
