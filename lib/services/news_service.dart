import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/news_model.dart';

class NewsService {
  static const String _storageKey = 'yayasan_zainul_ilah_news';

  Future<List<NewsModel>> getNews() async {
    final prefs = await SharedPreferences.getInstance();
    final String? dataString = prefs.getString(_storageKey);

    if (dataString == null) return [];

    final List<dynamic> decoded = json.decode(dataString);
    return decoded.map((item) => NewsModel.fromJson(item)).toList();
  }

  Future<void> saveNews(List<NewsModel> list) async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = json.encode(list.map((i) => i.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  Future<void> addNews(NewsModel item) async {
    final list = await getNews();
    list.insert(0, item);
    await saveNews(list);
  }

  Future<void> updateNews(NewsModel updated) async {
    final list = await getNews();
    final index = list.indexWhere((i) => i.id == updated.id);
    if (index != -1) {
      list[index] = updated;
      await saveNews(list);
    }
  }

  Future<void> deleteNews(String id) async {
    final list = await getNews();
    list.removeWhere((i) => i.id == id);
    await saveNews(list);
  }
}
