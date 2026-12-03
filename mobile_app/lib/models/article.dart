class Article {
  final String id;
  final String date;
  final String sourceName;
  final String sourceUrl;
  final String category;
  final String titleUr;
  final String summaryUr;
  final String bodyUr;
  final String titleSd;
  final String summarySd;
  final String bodySd;

  const Article({
    required this.id,
    required this.date,
    required this.sourceName,
    required this.sourceUrl,
    required this.category,
    required this.titleUr,
    required this.summaryUr,
    required this.bodyUr,
    required this.titleSd,
    required this.summarySd,
    required this.bodySd,
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      id: json['id'] as String,
      date: json['date'] as String,
      sourceName: json['source_name'] as String,
      sourceUrl: json['source_url'] as String,
      category: json['category'] as String,
      titleUr: json['title_ur'] as String,
      summaryUr: json['summary_ur'] as String,
      bodyUr: json['body_ur'] as String,
      titleSd: json['title_sd'] as String,
      summarySd: json['summary_sd'] as String,
      bodySd: json['body_sd'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date,
      'source_name': sourceName,
      'source_url': sourceUrl,
      'category': category,
      'title_ur': titleUr,
      'summary_ur': summaryUr,
      'body_ur': bodyUr,
      'title_sd': titleSd,
      'summary_sd': summarySd,
      'body_sd': bodySd,
    };
  }

  String titleFor(String lang) => lang == 'sd' ? titleSd : titleUr;
  String summaryFor(String lang) => lang == 'sd' ? summarySd : summaryUr;
  String bodyFor(String lang) => lang == 'sd' ? bodySd : bodyUr;
}
