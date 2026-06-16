import 'package:http/http.dart' as http;
import 'dart:convert';

class AcademicService {
  // Gunakan IP 127.0.0.1 karena kita menguji di browser (Chrome)
  // Jika berpindah ke emulator Android, ganti dengan 10.0.2.2
  final String baseUrl = "http://localhost:5000"; 

  // ==================== FUNGSI MEMUAT RAPOR & NILAI ====================
  Future<List<dynamic>> ambilDataRapor(String nis) async {
    final url = Uri.parse("$baseUrl/nilai/$nis");
    
    print("==================================================");
    print("[AKADEMIK API] Memulai pengambilan data Rapor...");
    print("Target Endpoint : $url");
    print("Parameter NIS   : $nis");
    print("--------------------------------------------------");

    try {
      final response = await http.get(url).timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        final responJson = jsonDecode(response.body);
        List<dynamic> listNilai = responJson['data'];
        
        print("[SERVER RESPONSE] Berhasil memuat data nilai.");
        print("Jumlah Mata Pelajaran Ditemukan: ${listNilai.length}");
        print("Status          : Data siap dialirkan ke antarmuka UI.");
        print("==================================================");
        return listNilai;
      } else {
        print("[SERVER ERROR] Gagal mengambil nilai. Kode Status: ${response.statusCode}");
        print("==================================================");
        return [];
      }
    } catch (e) {
      print("[KONEKSI GAGAL] Masalah jaringan atau server Python mati. Detail: $e");
      print("==================================================");
      return [];
    }
  }

  // ==================== FUNGSI MEMUAT KALENDER ====================
  Future<List<dynamic>> ambilKalenderAkademik() async {
    final url = Uri.parse("$baseUrl/kalender");
    
    print("==================================================");
    print("[AKADEMIK API] Memulai pengambilan Kalender Akademik...");
    print("Target Endpoint : $url");
    print("--------------------------------------------------");

    try {
      final response = await http.get(url).timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        final responJson = jsonDecode(response.body);
        List<dynamic> listAgenda = responJson['data'];
        
        print("[SERVER RESPONSE] Berhasil memuat kalender akademik.");
        print("Jumlah Agenda Mendatang: ${listAgenda.length}");
        print("==================================================");
        return listAgenda;
      } else {
        print("[SERVER ERROR] Gagal mengambil kalender. Kode Status: ${response.statusCode}");
        print("==================================================");
        return [];
      }
    } catch (e) {
      print("[KONEKSI GAGAL] Gagal menghubungkan ke server untuk fitur Kalender. Detail: $e");
      print("==================================================");
      return [];
    }
  }

  // ==================== FUNGSI MEMUAT PENGUMUMAN ====================
  Future<List<dynamic>> ambilPengumuman() async {
    final url = Uri.parse("$baseUrl/pengumuman");
    
    print("==================================================");
    print("[AKADEMIK API] Memulai pengambilan Surat Pengumuman...");
    print("Target Endpoint : $url");
    print("--------------------------------------------------");

    try {
      final response = await http.get(url).timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        final responJson = jsonDecode(response.body);
        List<dynamic> listSurat = responJson['data'];
        
        print("[SERVER RESPONSE] Berhasil memuat daftar surat edaran.");
        print("Jumlah Pengumuman Aktif: ${listSurat.length}");
        print("==================================================");
        return listSurat;
      } else {
        print("[SERVER ERROR] Gagal mengambil pengumuman. Kode Status: ${response.statusCode}");
        print("==================================================");
        return [];
      }
    } catch (e) {
      print("[KONEKSI GAGAL] Gagal menghubungkan ke server untuk fitur Pengumuman. Detail: $e");
      print("==================================================");
      return [];
    }
  }
}
