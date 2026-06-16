import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/jadwal_model.dart';

class JadwalService {
  static const String _storageKey = 'yayasan_zainul_ilah_jadwal';

  Future<List<JadwalModel>> getJadwal() async {
    final prefs = await SharedPreferences.getInstance();
    final String? dataString = prefs.getString(_storageKey);

    if (dataString == null) return [];

    final List<dynamic> decoded = json.decode(dataString);
    return decoded.map((item) => JadwalModel.fromJson(item)).toList();
  }

  Future<void> saveJadwal(List<JadwalModel> list) async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = json.encode(list.map((i) => i.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  Future<void> addJadwal(JadwalModel item) async {
    final list = await getJadwal();
    list.add(item);
    await saveJadwal(list);
  }

  Future<void> updateJadwal(JadwalModel updated) async {
    final list = await getJadwal();
    final index = list.indexWhere((i) => i.id == updated.id);
    if (index != -1) {
      list[index] = updated;
      await saveJadwal(list);
    }
  }

  Future<void> deleteJadwal(String id) async {
    final list = await getJadwal();
    list.removeWhere((i) => i.id == id);
    await saveJadwal(list);
  }
}
