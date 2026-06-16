import 'dart:ui';
import 'package:url_launcher/url_launcher.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../parent/parent_dashboard.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _nisController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  Future<void> _handleLogin() async {
    final nis = _nisController.text;
    final password = _passwordController.text;

    if (nis.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan isi Nomor Induk dan Kata Sandi')),
      );
      return;
    }

    // Menggunakan IP Localhost untuk pengujian server lokal (XAMPP/Python)
    // Catatan: Jika menggunakan Emulator Android, gunakan 'http://10.0.2.2:5000/login'
    final url = Uri.parse('http://localhost:5000/login'); 
    
    print("==================================================");
    print("[KONEKSI] Memulai pengiriman data login ke server...");
    print("Waktu Request : ${DateTime.now()}");
    print("Endpoint Target: $url");
    print("Data Payload  : { nis: $nis, password: [TERSEMBUNYI] }");
    print("--------------------------------------------------");

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"nis": nis, "password": password}),
      ).timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        print("[SERVER RESPONSE] Koneksi Berhasil (Status 200)");
        print("Status Login    : ${data['status']}");
        print("Pesan Server    : ${data['message']}");
        print("Sesi Pengguna   : Akun tervalidasi dengan aman.");
        print("==================================================");

        if (data['status'] == 'success') {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool('isLoggedIn', true);
          await prefs.setString('nis', nis);
          await prefs.setString('nama_siswa', data['user']['nama_siswa']); // Sesuai respons JSON API kita
          
          if (!mounted) return;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const ParentDashboard()),
          );
        }
      } else {
        print("[SERVER ERROR] Gagal memvalidasi data.");
        print("Kode Error : ${response.statusCode}");
        print("Pesan      : Periksa konfigurasi server atau jaringan.");
        print("==================================================");
        
        // Tampilkan pemberitahuan error ke pengguna (UI)
        String errorMessage = "Gagal memvalidasi data.";
        try {
          final errorData = jsonDecode(response.body);
          if (errorData['message'] != null) {
            errorMessage = errorData['message'];
          }
        } catch (_) {} // Abaikan jika body bukan JSON
        
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red[800],
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      print("[KONEKSI TIMEOUT] Tidak dapat terhubung ke server.");
      print("Detail Error : $e");
      print("Solusi       : Pastikan local server Python Anda sudah berjalan.");
      print("==================================================");
      
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak dapat terhubung ke server. Pastikan server lokal berjalan.'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _hubungiAdminViaWhatsApp() async {
    // Nomor WhatsApp Admin TU (Wajib diawali dengan 62)
    final String nomorAdmin = "6287747679594"; 
    
    final String pesan = "Assalamu'alaikum Admin Tata Usaha, saya wali murid lupa kata sandi untuk masuk ke aplikasi Yayasan Zainul Ilah. Mohon bantuan untuk melakukan reset kata sandi. Terima kasih.";
    final String urlPesan = Uri.encodeComponent(pesan);
    final Uri waUrl = Uri.parse("https://wa.me/$nomorAdmin?text=$urlPesan");

    print("==================================================");
    print("[SISTEM BANTUAN] Menginisiasi pengalihan ke WhatsApp...");
    print("Target Nomor   : +$nomorAdmin");
    print("Tindakan       : Membuka WhatsApp di luar aplikasi...");
    print("--------------------------------------------------");

    try {
      if (await canLaunchUrl(waUrl)) {
        await launchUrl(waUrl, mode: LaunchMode.externalApplication);
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Aplikasi WhatsApp tidak ditemukan atau tautan diblokir."),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print("[ERROR] Gagal memproses tautan WhatsApp: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true, // Memastikan gambar memanjang hingga ke bawah status bar
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Latar Belakang Layar Penuh (Immersive Background)
          Image.network(
            'https://images.unsplash.com/photo-1541829070764-84a7d30dd3f3?auto=format&fit=crop&q=80&w=800',
            fit: BoxFit.cover,
          ),
          // Efek pencahayaan redup (moody) di bagian bawah
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  Colors.black.withOpacity(0.95),
                  Colors.black.withOpacity(0.2),
                ],
              ),
            ),
          ),
          
          // 2. Area Formulir Login (Glassmorphism Elegan)
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withOpacity(0.2)),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Header Form
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1B5E20).withOpacity(0.8),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.school, size: 40, color: Colors.white),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Portal Akademik',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Silakan masuk menggunakan Nomor Induk',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                        const SizedBox(height: 32),
                        
                        // 3. Kolom Input NIS
                        TextFormField(
                          controller: _nisController,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            labelText: 'NIS',
                            labelStyle: const TextStyle(color: Colors.white70),
                            prefixIcon: const Icon(Icons.person, color: Colors.white70),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Colors.white30),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Colors.white),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        // 3. Kolom Input Kata Sandi
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            labelText: 'Kata Sandi',
                            labelStyle: const TextStyle(color: Colors.white70),
                            prefixIcon: const Icon(Icons.lock, color: Colors.white70),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword ? Icons.visibility : Icons.visibility_off,
                                color: Colors.white70,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Colors.white30),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Colors.white),
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                        
                        // 4. Tombol Aksi (CTA)
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _handleLogin,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange[700],
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            child: const Text(
                              'MASUK',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        TextButton(
                          onPressed: _hubungiAdminViaWhatsApp,
                          child: const Text(
                            'Lupa Kata Sandi?',
                            style: TextStyle(color: Colors.white70, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
