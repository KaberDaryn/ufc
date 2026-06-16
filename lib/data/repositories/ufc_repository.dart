import 'package:ufc_app/data/models/content_models.dart';

abstract class UfcRepository {
  Future<HomeFeed> loadHomeFeed();

  Future<List<NewsArticle>> loadNews();

  Future<List<Event>> loadEvents();

  Future<List<Athlete>> loadAthletes();

  Future<RankingsFeed> loadRankings();

  Future<List<MediaItem>> loadMedia();

  Future<NewsArticle?> getNewsBySlug(String slug);

  Future<Event?> getEventBySlug(String slug);

  Future<Athlete?> getAthleteBySlug(String slug);

  Future<SearchResults> search(SearchFilters filters);
}
