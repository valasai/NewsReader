import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/article.dart';

class FeedService {
  final http.Client _client;
  final String feedUrl;

  FeedService({http.Client? client, this.feedUrl = AppConfig.feedUrl})
      : _client = client ?? http.Client();

  Future<List<Article>> fetchArticles() async {
    final response = await _client
        .get(Uri.parse(feedUrl))
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode}');
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes))
        as Map<String, dynamic>;
    final list = decoded['articles'] as List<dynamic>? ?? [];
    return list
        .map((e) => Article.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
