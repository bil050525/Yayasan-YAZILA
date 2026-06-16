import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/kajian_model.dart';

class KajianService {
  static const String _storageKey = 'yayasan_zainul_ilah_kajian';

  // Ambil semua kajian
  Future<List<KajianModel>> getKajian() async {
    final prefs = await SharedPreferences.getInstance();
    final String? kajianString = prefs.getString(_storageKey);

    if (kajianString == null) {
      return []; // Mulai dari daftar kosong sesuai permintaan
    }

    final List<dynamic> decoded = json.decode(kajianString);
    return decoded.map((item) => KajianModel.fromJson(item)).toList();
  }

  // Simpan seluruh list kajian
  Future<void> saveKajian(List<KajianModel> kajianList) async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = json.encode(kajianList.map((k) => k.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  // Tambah kajian baru
  Future<void> addKajian(KajianModel kajian) async {
    final list = await getKajian();
    
    // Jika kajian baru ini dijadikan "Hero" (Utama), matikan hero pada kajian lain
    if (kajian.isHero) {
      for (int i = 0; i < list.length; i++) {
        list[i] = list[i].copyWith(isHero: false);
      }
    }

    list.insert(0, kajian); // Tambah di paling atas
    await saveKajian(list);
  }

  // Update kajian
  Future<void> updateKajian(KajianModel updatedKajian) async {
    final list = await getKajian();
    
    if (updatedKajian.isHero) {
      for (int i = 0; i < list.length; i++) {
        list[i] = list[i].copyWith(isHero: false);
      }
    }

    final index = list.indexWhere((k) => k.id == updatedKajian.id);
    if (index != -1) {
      list[index] = updatedKajian;
      await saveKajian(list);
    }
  }

  // Hapus kajian
  Future<void> deleteKajian(String id) async {
    final list = await getKajian();
    list.removeWhere((k) => k.id == id);
    await saveKajian(list);
  }
}
