import 'package:ufc_app/data/models/content_models.dart';
import 'package:ufc_app/data/repositories/seed_ufc_repository.dart';
import 'package:ufc_app/data/repositories/ufc_repository.dart';
import 'package:ufc_app/network/api_result.dart';
import 'package:ufc_app/network/ufc_api_config.dart';
import 'package:ufc_app/network/ufc_api_service.dart';

class NetworkUfcRepository implements UfcRepository {
  NetworkUfcRepository({UfcApiService? apiService, UfcRepository? fallback})
    : _apiService =
          apiService ??
          UfcApiService(
            client: UfcApiConfig.createClient(),
            baseUri: UfcApiConfig.baseUri,
          ),
      _fallback = fallback ?? SeedUfcRepository();

  final UfcApiService _apiService;
  final UfcRepository _fallback;

  List<Event>? _events;
  List<Athlete>? _athletes;
  List<NewsArticle>? _news;

  Future<ApiResult<List<Event>>> fetchNetworkEvents({
    bool simulateFailure = false,
  }) async {
    final result = await _apiService.fetchEvents(
      simulateFailure: simulateFailure,
    );
    if (result case ApiSuccess<List<Event>>(:final data)) {
      _events = data;
    }
    return result;
  }

  Future<ApiResult<List<Athlete>>> fetchNetworkFighters({
    bool simulateFailure = false,
  }) async {
    final result = await _apiService.fetchFighters(
      simulateFailure: simulateFailure,
    );
    if (result case ApiSuccess<List<Athlete>>(:final data)) {
      _athletes = data;
    }
    return result;
  }

  @override
  Future<HomeFeed> loadHomeFeed() => _fallback.loadHomeFeed();

  @override
  Future<List<NewsArticle>> loadNews() async {
    if (_news != null) {
      return _news!;
    }
    final result = await _apiService.fetchNews();
    if (result case ApiSuccess<List<NewsArticle>>(:final data)) {
      return _news = data;
    }
    return _news = await _fallback.loadNews();
  }

  @override
  Future<List<Event>> loadEvents() async {
    if (_events != null) {
      return _events!;
    }
    final result = await fetchNetworkEvents();
    if (result case ApiSuccess<List<Event>>(:final data)) {
      return _events = data;
    }
    return _events = await _fallback.loadEvents();
  }

  @override
  Future<List<Athlete>> loadAthletes() async {
    if (_athletes != null) {
      return _athletes!;
    }
    final result = await fetchNetworkFighters();
    if (result case ApiSuccess<List<Athlete>>(:final data)) {
      return _athletes = data;
    }
    return _athletes = await _fallback.loadAthletes();
  }

  @override
  Future<RankingsFeed> loadRankings() => _fallback.loadRankings();

  @override
  Future<List<MediaItem>> loadMedia() => _fallback.loadMedia();

  @override
  Future<NewsArticle?> getNewsBySlug(String slug) async {
    final news = await loadNews();
    for (final article in news) {
      if (article.slug == slug) {
        return article;
      }
    }
    return _fallback.getNewsBySlug(slug);
  }

  @override
  Future<Event?> getEventBySlug(String slug) async {
    final events = await loadEvents();
    for (final event in events) {
      if (event.slug == slug) {
        return event;
      }
    }
    return null;
  }

  @override
  Future<Athlete?> getAthleteBySlug(String slug) async {
    final athletes = await loadAthletes();
    for (final athlete in athletes) {
      if (athlete.slug == slug) {
        return athlete;
      }
    }
    return null;
  }

  @override
  Future<SearchResults> search(SearchFilters filters) async {
    final normalizedQuery = filters.query.trim().toLowerCase();
    final news = await loadNews();
    final events = await loadEvents();
    final athletes = await loadAthletes();
    final media = await loadMedia();

    bool matchesQuery(List<String> parts) {
      if (normalizedQuery.isEmpty) {
        return true;
      }
      return parts.any(
        (part) => part.toLowerCase().contains(normalizedQuery),
      );
    }

    final matchedNews =
        filters.type == SearchType.all || filters.type == SearchType.news
        ? news
              .where(
                (article) => matchesQuery([
                  article.title,
                  article.subtitle,
                  article.summary,
                  article.category,
                ]),
              )
              .toList(growable: false)
        : const <NewsArticle>[];

    final matchedEvents =
        filters.type == SearchType.all || filters.type == SearchType.events
        ? events
              .where(
                (event) => matchesQuery([
                  event.title,
                  event.subtitle,
                  event.city,
                  event.venue,
                  event.headline,
                ]),
              )
              .toList(growable: false)
        : const <Event>[];

    final matchedAthletes =
        filters.type == SearchType.all || filters.type == SearchType.athletes
        ? athletes.where((athlete) {
            final passesQuery = matchesQuery([
              athlete.name,
              athlete.nickname ?? '',
              athlete.division,
              athlete.bio,
              athlete.style,
            ]);
            final passesStatus =
                filters.status == null ||
                athlete.status.toLowerCase() == filters.status!.toLowerCase();
            final passesDivision =
                filters.division == null ||
                athlete.division.toLowerCase() ==
                    filters.division!.toLowerCase();
            final passesStyle =
                filters.style == null ||
                athlete.style.toLowerCase() == filters.style!.toLowerCase();
            return passesQuery &&
                passesStatus &&
                passesDivision &&
                passesStyle;
          }).toList(growable: false)
        : const <Athlete>[];

    final matchedMedia =
        filters.type == SearchType.all || filters.type == SearchType.videos
        ? media
              .where(
                (item) => matchesQuery([
                  item.title,
                  item.label,
                  item.summary,
                  item.type,
                ]),
              )
              .toList(growable: false)
        : const <MediaItem>[];

    return SearchResults(
      filters: filters,
      news: matchedNews,
      events: matchedEvents,
      athletes: matchedAthletes,
      media: matchedMedia,
    );
  }

  void dispose() {
    _apiService.close();
  }
}
