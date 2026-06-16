import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/program_model.dart';

class ProgramService {
  static const String _storageKey = 'yayasan_zainul_ilah_programs';

  Future<List<ProgramModel>> getPrograms() async {
    final prefs = await SharedPreferences.getInstance();
    final String? dataString = prefs.getString(_storageKey);

    if (dataString == null) return [];

    final List<dynamic> decoded = json.decode(dataString);
    return decoded.map((item) => ProgramModel.fromJson(item)).toList();
  }

  Future<void> savePrograms(List<ProgramModel> list) async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = json.encode(list.map((i) => i.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  Future<void> addProgram(ProgramModel item) async {
    final list = await getPrograms();
    list.add(item);
    await savePrograms(list);
  }

  Future<void> updateProgram(ProgramModel updated) async {
    final list = await getPrograms();
    final index = list.indexWhere((i) => i.id == updated.id);
    if (index != -1) {
      list[index] = updated;
      await savePrograms(list);
    }
  }

  Future<void> deleteProgram(String id) async {
    final list = await getPrograms();
    list.removeWhere((i) => i.id == id);
    await savePrograms(list);
  }
}
