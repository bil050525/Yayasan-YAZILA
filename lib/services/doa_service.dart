import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/doa_model.dart';

class DoaService {
  static const String _storageKey = 'yayasan_zainul_ilah_doas';

  // Daftar Doa Default (Bawaan)
  final List<DoaModel> _defaultDoas = [
    DoaModel(
      id: '1',
      title: 'Doa Sebelum Belajar',
      arabic: 'رَبِّ زِدْنِي عِلْمًا وَارْزُقْنِي فَهْمًا',
      latin: 'Rabbi zidnii \'ilman warzuqnii fahman',
      translation: 'Ya Tuhanku, tambahkanlah kepadaku ilmu pengetahuan dan berikanlah kepadaku karunia untuk memahaminya.',
    ),
    DoaModel(
      id: '2',
      title: 'Doa Untuk Orang Tua',
      arabic: 'رَبِّ اغْفِرْ لِي وَلِوَالِدَيَّ',
      latin: 'Rabbighfir lii waliwaalidayya',
      translation: 'Ya Tuhanku, ampunilah dosaku dan dosa kedua orang tuaku.',
    ),
    DoaModel(
      id: '3',
      title: 'Doa Kebaikan Dunia Akhirat',
      arabic: 'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً',
      latin: 'Rabbanaa aatinaa fiddunyaa hasanah',
      translation: 'Ya Tuhan kami, berilah kami kebaikan di dunia dan kebaikan di akhirat.',
    ),
    DoaModel(
      id: '4',
      title: 'Doa Masuk Masjid',
      arabic: 'اللَّهُمَّ افْتَحْ لِي أَبْوَابَ رَحْمَتِكَ',
      latin: 'Allahummaftah lii abwaaba rahmatika',
      translation: 'Ya Allah, bukakanlah untukku pintu-pintu rahmat-Mu.',
    ),
    DoaModel(
      id: '5',
      title: 'Doa Keluar Masjid',
      arabic: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ مِنْ فَضْلِكَ',
      latin: 'Allahumma inni as-aluka min fadhlika',
      translation: 'Ya Allah, sesungguhnya aku memohon karunia-Mu.',
    ),
  ];

  // Ambil semua doa
  Future<List<DoaModel>> getDoas() async {
    final prefs = await SharedPreferences.getInstance();
    final String? doasString = prefs.getString(_storageKey);

    if (doasString == null) {
      // Jika data kosong, gunakan default dan simpan
      await saveDoas(_defaultDoas);
      return _defaultDoas;
    }

    final List<dynamic> decoded = json.decode(doasString);
    return decoded.map((item) => DoaModel.fromJson(item)).toList();
  }

  // Simpan seluruh list doa
  Future<void> saveDoas(List<DoaModel> doas) async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = json.encode(doas.map((d) => d.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  // Tambah doa baru
  Future<void> addDoa(DoaModel doa) async {
    final doas = await getDoas();
    doas.add(doa);
    await saveDoas(doas);
  }

  // Update doa
  Future<void> updateDoa(DoaModel updatedDoa) async {
    final doas = await getDoas();
    final index = doas.indexWhere((d) => d.id == updatedDoa.id);
    if (index != -1) {
      doas[index] = updatedDoa;
      await saveDoas(doas);
    }
  }

  // Hapus doa
  Future<void> deleteDoa(String id) async {
    final doas = await getDoas();
    doas.removeWhere((d) => d.id == id);
    await saveDoas(doas);
  }
}
