import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:ufc_app/data/models/content_models.dart';
import 'package:ufc_app/data/repositories/ufc_repository.dart';

class SeedUfcRepository implements UfcRepository {
  SeedUfcRepository();

  static const _homePath = 'assets/seeds/home.json';
  static const _newsPath = 'assets/seeds/news.json';
  static const _eventsPath = 'assets/seeds/events.json';
  static const _athletesPath = 'assets/seeds/athletes.json';
  static const _rankingsPath = 'assets/seeds/rankings.json';
  static const _mediaPath = 'assets/seeds/media.json';

  HomeSeed? _homeSeed;
  List<NewsArticle>? _news;
  List<Event>? _events;
  List<Athlete>? _athletes;
  RankingsFeed? _rankings;
  List<MediaItem>? _media;

  Future<List<Map<String, dynamic>>> _readList(String path) async {
    final jsonString = await rootBundle.loadString(path);
    final decoded = jsonDecode(jsonString) as List<dynamic>;
    return decoded
        .map((item) => item as Map<String, dynamic>)
        .toList(growable: false);
  }

  Future<Map<String, dynamic>> _readMap(String path) async {
    final jsonString = await rootBundle.loadString(path);
    return jsonDecode(jsonString) as Map<String, dynamic>;
  }

  @override
  Future<List<NewsArticle>> loadNews() async {
    return _news ??= (await _readList(
      _newsPath,
    )).map(NewsArticle.fromJson).toList(growable: false);
  }

  @override
  Future<List<Event>> loadEvents() async {
    return _events ??= (await _readList(
      _eventsPath,
    )).map(Event.fromJson).toList(growable: false);
  }

  @override
  Future<List<Athlete>> loadAthletes() async {
    return _athletes ??= (await _readList(
      _athletesPath,
    )).map(Athlete.fromJson).toList(growable: false);
  }

  @override
  Future<RankingsFeed> loadRankings() async {
    return _rankings ??= RankingsFeed.fromJson(await _readMap(_rankingsPath));
  }

  @override
  Future<List<MediaItem>> loadMedia() async {
    return _media ??= (await _readList(
      _mediaPath,
    )).map(MediaItem.fromJson).toList(growable: false);
  }

  Future<HomeSeed> _loadHomeSeed() async {
    return _homeSeed ??= HomeSeed.fromJson(await _readMap(_homePath));
  }

  @override
  Future<HomeFeed> loadHomeFeed() async {
    final seed = await _loadHomeSeed();
    final news = await loadNews();
    final events = await loadEvents();
    final athletes = await loadAthletes();
    final media = await loadMedia();

    final newsBySlug = {for (final item in news) item.slug: item};
    final eventsBySlug = {for (final item in events) item.slug: item};
    final athletesBySlug = {for (final item in athletes) item.slug: item};
    final mediaBySlug = {for (final item in media) item.slug: item};

    final hero = newsBySlug[seed.heroSlug] ?? news.first;
    final topStories = <TopStory>[];
    for (var i = 0; i < seed.topStorySlugs.length; i++) {
      final article = newsBySlug[seed.topStorySlugs[i]];
      if (article != null) {
        topStories.add(TopStory(rank: i + 1, article: article));
      }
    }

    return HomeFeed(
      snapshotDate: seed.snapshotDate,
      heroStory: hero,
      topStories: topStories,
      events: seed.featuredEventSlugs
          .map((slug) => eventsBySlug[slug])
          .whereType<Event>()
          .toList(growable: false),
      athletes: seed.featuredAthleteSlugs
          .map((slug) => athletesBySlug[slug])
          .whereType<Athlete>()
          .toList(growable: false),
      latestNews: seed.latestNewsSlugs
          .map((slug) => newsBySlug[slug])
          .whereType<NewsArticle>()
          .toList(growable: false),
      media: seed.featuredMediaSlugs
          .map((slug) => mediaBySlug[slug])
          .whereType<MediaItem>()
          .toList(growable: false),
    );
  }

  @override
  Future<NewsArticle?> getNewsBySlug(String slug) async {
    final news = await loadNews();
    for (final article in news) {
      if (article.slug == slug) {
        return article;
      }
    }
    return null;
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

  bool _matchesText(String haystack, String needle) {
    return haystack.toLowerCase().contains(needle.toLowerCase());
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
      return parts.any((part) => _matchesText(part, normalizedQuery));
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
        ? athletes
              .where((athlete) {
                final passesQuery = matchesQuery([
                  athlete.name,
                  athlete.nickname ?? '',
                  athlete.division,
                  athlete.bio,
                  athlete.style,
                ]);
                final passesStatus =
                    filters.status == null ||
                    athlete.status.toLowerCase() ==
                        filters.status!.toLowerCase();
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
              })
              .toList(growable: false)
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
}
