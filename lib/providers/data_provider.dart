import 'package:flutter/material.dart';
import '../models/news_model.dart';
import '../models/program_model.dart';
import '../services/news_service.dart';
import '../services/program_service.dart';

class DataProvider with ChangeNotifier {
  final NewsService _newsService = NewsService();
  final ProgramService _programService = ProgramService();
  List<NewsModel> _newsList = [];
  List<ProgramModel> _programsList = [];

  DataProvider() {
    initData();
  }

  Future<void> initData() async {
    await loadNews();
    await loadPrograms();
  }

  List<NewsModel> get newsList => _newsList;
  List<ProgramModel> get programsList => _programsList;

  Future<void> loadNews() async {
    _newsList = await _newsService.getNews();
    notifyListeners();
  }

  Future<void> loadPrograms() async {
    _programsList = await _programService.getPrograms();
    notifyListeners();
  }

  // Manajemen Berita (Permanen)
  Future<void> addNews(NewsModel news) async {
    await _newsService.addNews(news);
    await loadNews();
  }

  Future<void> updateNews(String id, NewsModel updatedNews) async {
    await _newsService.updateNews(updatedNews);
    await loadNews();
  }

  Future<void> deleteNews(String id) async {
    await _newsService.deleteNews(id);
    await loadNews();
  }

  // Manajemen Program (Permanen)
  Future<void> addProgram(ProgramModel program) async {
    await _programService.addProgram(program);
    await loadPrograms();
  }

  Future<void> updateProgram(String id, ProgramModel updatedProgram) async {
    await _programService.updateProgram(updatedProgram);
    await loadPrograms();
  }

  Future<void> deleteProgram(String id) async {
    await _programService.deleteProgram(id);
    await loadPrograms();
  }
}
