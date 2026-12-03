import 'dart:convert';

import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/article.dart';

class StorageService {
  static const String _articlesBoxName = 'articles_box';
  static const String _bookmarksBoxName = 'bookmarks_box';
  static const String _articlesKey = 'cached_articles';
  static const String _langKey = 'language';
  static const String _fontSizeKey = 'font_size';

  Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox<String>(_articlesBoxName);
    await Hive.openBox<String>(_bookmarksBoxName);
  }

  Future<List<Article>> getCachedArticles() async {
    final box = Hive.box<String>(_articlesBoxName);
    final raw = box.get(_articlesKey);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => Article.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> cacheArticles(List<Article> articles) async {
    final box = Hive.box<String>(_articlesBoxName);
    final encoded = jsonEncode(articles.map((a) => a.toJson()).toList());
    await box.put(_articlesKey, encoded);
  }

  Future<List<Article>> getBookmarks() async {
    final box = Hive.box<String>(_bookmarksBoxName);
    return box.values
        .map((raw) => Article.fromJson(jsonDecode(raw) as Map<String, dynamic>))
        .toList();
  }

  Future<void> toggleBookmark(Article article) async {
    final box = Hive.box<String>(_bookmarksBoxName);
    if (box.containsKey(article.id)) {
      await box.delete(article.id);
    } else {
      await box.put(article.id, jsonEncode(article.toJson()));
    }
  }

  Future<String> getLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_langKey) ?? 'ur';
  }

  Future<void> setLanguage(String lang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_langKey, lang);
  }

  Future<double> getFontSize() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_fontSizeKey) ?? 19.0;
  }

  Future<void> setFontSize(double size) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_fontSizeKey, size);
  }
}
