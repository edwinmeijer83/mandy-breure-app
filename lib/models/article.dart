class Article {
  final String id;
  final String title;
  final String slug;
  final String contentHtml;
  final String? thumbnailUrl;
  final int readTimeMinutes;
  final ArticleCategory? category;
  final DateTime? publishedAt;

  Article({
    required this.id,
    required this.title,
    required this.slug,
    required this.contentHtml,
    this.thumbnailUrl,
    this.readTimeMinutes = 3,
    this.category,
    this.publishedAt,
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      id: json['id'],
      title: json['title'],
      slug: json['slug'],
      contentHtml: json['content_html'],
      thumbnailUrl: json['thumbnail_url'],
      readTimeMinutes: json['read_time_minutes'] ?? 3,
      category: json['category'] != null
          ? ArticleCategory.fromJson(json['category'])
          : null,
      publishedAt: json['published_at'] != null
          ? DateTime.parse(json['published_at'])
          : null,
    );
  }
}

class ArticleCategory {
  final int id;
  final String nameNl;
  final String slug;
  final int sortOrder;

  ArticleCategory({
    required this.id,
    required this.nameNl,
    required this.slug,
    this.sortOrder = 0,
  });

  factory ArticleCategory.fromJson(Map<String, dynamic> json) {
    return ArticleCategory(
      id: json['id'],
      nameNl: json['name_nl'],
      slug: json['slug'],
      sortOrder: json['sort_order'] ?? 0,
    );
  }
}
