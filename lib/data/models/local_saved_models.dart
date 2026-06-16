import 'package:ufc_app/data/models/content_models.dart';

class SavedItem {
  const SavedItem({
    required this.id,
    required this.itemType,
    required this.slug,
    required this.title,
    this.subtitle,
    this.imageUrl,
    required this.sourceUrl,
    required this.createdAt,
  });

  factory SavedItem.event(Event event) {
    return SavedItem(
      id: 'event:${event.slug}',
      itemType: SavedItemType.event,
      slug: event.slug,
      title: event.title,
      subtitle: event.subtitle,
      imageUrl: event.imageUrl,
      sourceUrl: event.sourceUrl,
      createdAt: DateTime.now(),
    );
  }

  factory SavedItem.athlete(Athlete athlete) {
    return SavedItem(
      id: 'athlete:${athlete.slug}',
      itemType: SavedItemType.athlete,
      slug: athlete.slug,
      title: athlete.name,
      subtitle: athlete.division,
      imageUrl: athlete.imageUrl,
      sourceUrl: athlete.sourceUrl,
      createdAt: DateTime.now(),
    );
  }

  factory SavedItem.article(NewsArticle article) {
    return SavedItem(
      id: 'news:${article.slug}',
      itemType: SavedItemType.news,
      slug: article.slug,
      title: article.title,
      subtitle: article.category,
      imageUrl: article.imageUrl,
      sourceUrl: article.sourceUrl,
      createdAt: DateTime.now(),
    );
  }

  final String id;
  final String itemType;
  final String slug;
  final String title;
  final String? subtitle;
  final String? imageUrl;
  final String sourceUrl;
  final DateTime createdAt;
}

class SavedItemType {
  static const event = 'event';
  static const athlete = 'athlete';
  static const news = 'news';
  static const media = 'media';
}

class SearchHistoryEntry {
  const SearchHistoryEntry({
    required this.id,
    required this.query,
    required this.type,
    required this.createdAt,
  });

  final String id;
  final String query;
  final String type;
  final DateTime createdAt;
}

class OfflineCachedItem {
  const OfflineCachedItem({
    required this.id,
    required this.itemType,
    required this.slug,
    required this.payloadJson,
    required this.cachedAt,
    this.expiresAt,
  });

  final String id;
  final String itemType;
  final String slug;
  final String payloadJson;
  final DateTime cachedAt;
  final DateTime? expiresAt;
}
