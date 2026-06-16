import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/buletin_model.dart';

class BuletinService {
  static const String _storageKey = 'yayasan_zainul_ilah_buletin';

  Future<List<BuletinModel>> getBuletin() async {
    final prefs = await SharedPreferences.getInstance();
    final String? dataString = prefs.getString(_storageKey);

    if (dataString == null) return [];

    final List<dynamic> decoded = json.decode(dataString);
    return decoded.map((item) => BuletinModel.fromJson(item)).toList();
  }

  Future<void> saveBuletin(List<BuletinModel> list) async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = json.encode(list.map((i) => i.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  Future<void> addBuletin(BuletinModel item) async {
    final list = await getBuletin();
    list.insert(0, item); // Artikel terbaru di atas
    await saveBuletin(list);
  }

  Future<void> updateBuletin(BuletinModel updated) async {
    final list = await getBuletin();
    final index = list.indexWhere((i) => i.id == updated.id);
    if (index != -1) {
      list[index] = updated;
      await saveBuletin(list);
    }
  }

  Future<void> deleteBuletin(String id) async {
    final list = await getBuletin();
    list.removeWhere((i) => i.id == id);
    await saveBuletin(list);
  }
}
