import 'package:flutter/foundation.dart';

import '../models/article.dart';
import '../services/feed_service.dart';
import '../services/storage_service.dart';

class AppState extends ChangeNotifier {
  final FeedService _feedService;
  final StorageService _storageService;

  List<Article> _articles = [];
  List<Article> _bookmarks = [];
  String _language = 'ur';
  double _fontSize = 19.0;
  bool _isLoading = false;
  bool _isOffline = false;

  AppState({
    FeedService? feedService,
    StorageService? storageService,
    List<Article>? initialArticles,
    String initialLanguage = 'ur',
    double initialFontSize = 19.0,
  })  : _feedService = feedService ?? FeedService(),
        _storageService = storageService ?? StorageService(),
        _articles = initialArticles ?? [],
        _language = initialLanguage,
        _fontSize = initialFontSize;

  List<Article> get articles => _articles;
  List<Article> get bookmarks => _bookmarks;
  String get language => _language;
  double get fontSize => _fontSize;
  bool get isLoading => _isLoading;
  bool get isOffline => _isOffline;

  bool isBookmarked(String id) => _bookmarks.any((a) => a.id == id);

  Future<void> initialize() async {
    _language = await _storageService.getLanguage();
    _fontSize = await _storageService.getFontSize();
    _articles = await _storageService.getCachedArticles();
    _bookmarks = await _storageService.getBookmarks();
    notifyListeners();
    await refreshFeed();
  }

  Future<void> refreshFeed() async {
    _isLoading = true;
    notifyListeners();
    try {
      final fetched = await _feedService.fetchArticles();
      _articles = fetched;
      _isOffline = false;
      await _storageService.cacheArticles(fetched);
    } catch (_) {
      _isOffline = true;
      if (_articles.isEmpty) {
        _articles = await _storageService.getCachedArticles();
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> setLanguage(String lang) async {
    _language = lang;
    await _storageService.setLanguage(_language);
    notifyListeners();
  }

  Future<void> toggleLanguage() async {
    const order = ['ur', 'sd', 'en'];
    final nextIndex = (order.indexOf(_language) + 1) % order.length;
    await setLanguage(order[nextIndex]);
  }

  Future<void> setFontSize(double size) async {
    _fontSize = size;
    await _storageService.setFontSize(size);
    notifyListeners();
  }

  Future<void> toggleBookmark(Article article) async {
    await _storageService.toggleBookmark(article);
    _bookmarks = await _storageService.getBookmarks();
    notifyListeners();
  }
}
