import 'package:flutter/material.dart';
import '../models/news_model.dart';
import '../models/program_model.dart';
import '../services/news_service.dart';

class DataProvider with ChangeNotifier {
  final NewsService _newsService = NewsService();
  List<NewsModel> _newsList = [];
  List<ProgramModel> _programsList = [];

  DataProvider() {
    loadNews();
  }

  List<NewsModel> get newsList => _newsList;
  List<ProgramModel> get programsList => _programsList;

  Future<void> loadNews() async {
    _newsList = await _newsService.getNews();
    notifyListeners();
  }

  // Manajemen Berita
  Future<void> addNews(NewsModel news) async {
    await _newsService.addNews(news);
    _newsList = await _newsService.getNews();
    notifyListeners();
  }

  Future<void> updateNews(String id, NewsModel updatedNews) async {
    await _newsService.updateNews(updatedNews);
    _newsList = await _newsService.getNews();
    notifyListeners();
  }

  Future<void> deleteNews(String id) async {
    await _newsService.deleteNews(id);
    _newsList = await _newsService.getNews();
    notifyListeners();
  }

  // Manajemen Program
  void addProgram(ProgramModel program) {
    _programsList.insert(0, program);
    notifyListeners();
  }

  void updateProgram(String id, ProgramModel updatedProgram) {
    int index = _programsList.indexWhere((p) => p.id == id);
    if (index != -1) {
      _programsList[index] = updatedProgram;
      notifyListeners();
    }
  }

  void deleteProgram(String id) {
    _programsList.removeWhere((p) => p.id == id);
    notifyListeners();
  }
}
