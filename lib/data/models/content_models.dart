import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:json_annotation/json_annotation.dart';

part 'content_models.g.dart';

@JsonSerializable()
class NewsArticle {
  const NewsArticle({
    required this.slug,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.publishedAt,
    required this.summary,
    required this.sourceUrl,
    this.imageUrl,
  });

  factory NewsArticle.fromJson(Map<String, dynamic> json) =>
      _$NewsArticleFromJson(json);

  final String slug;
  final String title;
  final String subtitle;
  final String category;
  final DateTime publishedAt;
  final String summary;
  final String sourceUrl;
  final String? imageUrl;

  Map<String, dynamic> toJson() => _$NewsArticleToJson(this);
}

@JsonSerializable()
class FightBout {
  const FightBout({
    required this.redCorner,
    required this.blueCorner,
    required this.division,
    required this.isMainCard,
  });

  factory FightBout.fromJson(Map<String, dynamic> json) =>
      _$FightBoutFromJson(json);

  final String redCorner;
  final String blueCorner;
  final String division;
  @JsonKey(defaultValue: false)
  final bool isMainCard;

  Map<String, dynamic> toJson() => _$FightBoutToJson(this);
}

@JsonSerializable(explicitToJson: true)
class Event {
  const Event({
    required this.slug,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.city,
    required this.venue,
    required this.date,
    required this.headline,
    required this.summary,
    required this.sourceUrl,
    required this.watchUrl,
    required this.ticketUrl,
    required this.relatedNewsSlugs,
    required this.mediaSlugs,
    required this.bouts,
    this.imageUrl,
  });

  factory Event.fromJson(Map<String, dynamic> json) => _$EventFromJson(json);

  final String slug;
  final String title;
  final String subtitle;
  final String status;
  final String city;
  final String venue;
  final DateTime date;
  final String headline;
  final String summary;
  final String sourceUrl;
  final String watchUrl;
  final String ticketUrl;
  final String? imageUrl;
  final List<String> relatedNewsSlugs;
  final List<String> mediaSlugs;
  final List<FightBout> bouts;

  bool get isPast => date.isBefore(DateTime.now().toUtc());

  String get computedStatus => isPast ? 'Past' : status;

  Map<String, dynamic> toJson() => _$EventToJson(this);
}

@JsonSerializable()
class Athlete {
  const Athlete({
    required this.slug,
    required this.name,
    required this.nickname,
    required this.division,
    required this.status,
    required this.style,
    required this.stance,
    required this.hometown,
    required this.record,
    required this.bio,
    required this.sourceUrl,
    required this.nextFight,
    required this.lastFight,
    required this.stats,
    required this.relatedNewsSlugs,
    this.imageUrl,
  });

  factory Athlete.fromJson(Map<String, dynamic> json) =>
      _$AthleteFromJson(json);

  final String slug;
  final String name;
  final String? nickname;
  final String division;
  final String status;
  final String style;
  final String stance;
  final String hometown;
  final String record;
  final String bio;
  final String sourceUrl;
  final String? imageUrl;
  final String nextFight;
  final String lastFight;
  final Map<String, String> stats;
  final List<String> relatedNewsSlugs;

  Map<String, dynamic> toJson() => _$AthleteToJson(this);
}

@JsonSerializable()
class RankingEntry {
  const RankingEntry({
    required this.rank,
    required this.athleteSlug,
    required this.name,
    required this.note,
    this.record,
  });

  factory RankingEntry.fromJson(Map<String, dynamic> json) =>
      _$RankingEntryFromJson(json);

  final int rank;
  final String athleteSlug;
  final String name;
  final String? record;
  final String? note;

  Map<String, dynamic> toJson() => _$RankingEntryToJson(this);
}

@JsonSerializable(explicitToJson: true)
class RankingDivision {
  const RankingDivision({
    required this.slug,
    required this.title,
    required this.gender,
    required this.champion,
    required this.entries,
  });

  factory RankingDivision.fromJson(Map<String, dynamic> json) =>
      _$RankingDivisionFromJson(json);

  final String slug;
  final String title;
  final String gender;
  final String champion;
  final List<RankingEntry> entries;

  Map<String, dynamic> toJson() => _$RankingDivisionToJson(this);
}

@JsonSerializable(explicitToJson: true)
class RankingsFeed {
  const RankingsFeed({
    required this.snapshotDate,
    required this.lastUpdatedLabel,
    required this.divisions,
  });

  factory RankingsFeed.fromJson(Map<String, dynamic> json) =>
      _$RankingsFeedFromJson(json);

  final DateTime snapshotDate;
  final String lastUpdatedLabel;
  final List<RankingDivision> divisions;

  Map<String, dynamic> toJson() => _$RankingsFeedToJson(this);
}

@JsonSerializable()
class MediaItem {
  const MediaItem({
    required this.slug,
    required this.title,
    required this.label,
    required this.duration,
    required this.type,
    required this.summary,
    required this.sourceUrl,
    this.imageUrl,
  });

  factory MediaItem.fromJson(Map<String, dynamic> json) =>
      _$MediaItemFromJson(json);

  final String slug;
  final String title;
  final String label;
  final String duration;
  final String type;
  final String summary;
  final String sourceUrl;
  final String? imageUrl;

  Map<String, dynamic> toJson() => _$MediaItemToJson(this);
}

class TopStory {
  const TopStory({required this.rank, required this.article});

  final int rank;
  final NewsArticle article;
}

@JsonSerializable()
class HomeSeed {
  const HomeSeed({
    required this.snapshotDate,
    required this.heroSlug,
    required this.topStorySlugs,
    required this.featuredEventSlugs,
    required this.featuredAthleteSlugs,
    required this.latestNewsSlugs,
    required this.featuredMediaSlugs,
  });

  factory HomeSeed.fromJson(Map<String, dynamic> json) =>
      _$HomeSeedFromJson(json);

  final DateTime snapshotDate;
  final String heroSlug;
  final List<String> topStorySlugs;
  final List<String> featuredEventSlugs;
  final List<String> featuredAthleteSlugs;
  final List<String> latestNewsSlugs;
  final List<String> featuredMediaSlugs;

  Map<String, dynamic> toJson() => _$HomeSeedToJson(this);
}

class HomeFeed {
  const HomeFeed({
    required this.snapshotDate,
    required this.heroStory,
    required this.topStories,
    required this.events,
    required this.athletes,
    required this.latestNews,
    required this.media,
  });

  final DateTime snapshotDate;
  final NewsArticle heroStory;
  final List<TopStory> topStories;
  final List<Event> events;
  final List<Athlete> athletes;
  final List<NewsArticle> latestNews;
  final List<MediaItem> media;
}

enum SearchType { all, news, athletes, events, videos }

extension SearchTypeX on SearchType {
  String get queryValue => switch (this) {
    SearchType.all => 'all',
    SearchType.news => 'news',
    SearchType.athletes => 'athletes',
    SearchType.events => 'events',
    SearchType.videos => 'videos',
  };

  String get label => switch (this) {
    SearchType.all => 'All',
    SearchType.news => 'News',
    SearchType.athletes => 'Athletes',
    SearchType.events => 'Events',
    SearchType.videos => 'Watch',
  };

  static SearchType fromQuery(String? value) {
    return SearchType.values.firstWhere(
      (type) => type.queryValue == value,
      orElse: () => SearchType.all,
    );
  }
}

class SearchFilters {
  const SearchFilters({
    this.query = '',
    this.type = SearchType.all,
    this.status,
    this.division,
    this.style,
  });

  SearchFilters copyWith({
    String? query,
    SearchType? type,
    String? status,
    String? division,
    String? style,
    bool clearStatus = false,
    bool clearDivision = false,
    bool clearStyle = false,
  }) {
    return SearchFilters(
      query: query ?? this.query,
      type: type ?? this.type,
      status: clearStatus ? null : status ?? this.status,
      division: clearDivision ? null : division ?? this.division,
      style: clearStyle ? null : style ?? this.style,
    );
  }

  factory SearchFilters.fromQueryParameters(Map<String, String> params) {
    return SearchFilters(
      query: params['query'] ?? '',
      type: SearchTypeX.fromQuery(params['type']),
      status: params['status'],
      division: params['division'],
      style: params['style'],
    );
  }

  final String query;
  final SearchType type;
  final String? status;
  final String? division;
  final String? style;

  Map<String, String> toQueryParameters() {
    final params = <String, String>{};
    if (query.trim().isNotEmpty) {
      params['query'] = query.trim();
    }
    if (type != SearchType.all) {
      params['type'] = type.queryValue;
    }
    if (status != null && status!.isNotEmpty) {
      params['status'] = status!;
    }
    if (division != null && division!.isNotEmpty) {
      params['division'] = division!;
    }
    if (style != null && style!.isNotEmpty) {
      params['style'] = style!;
    }
    return params;
  }
}

class SearchResults {
  const SearchResults({
    required this.filters,
    required this.news,
    required this.events,
    required this.athletes,
    required this.media,
  });

  final SearchFilters filters;
  final List<NewsArticle> news;
  final List<Event> events;
  final List<Athlete> athletes;
  final List<MediaItem> media;

  bool get isEmpty =>
      news.isEmpty && events.isEmpty && athletes.isEmpty && media.isEmpty;
}

@JsonSerializable()
class SavedReminder {
  const SavedReminder({
    required this.id,
    required this.eventSlug,
    required this.eventTitle,
    required this.reminderType,
    required this.watchMode,
    required this.notificationWindow,
    required this.remindAt,
    required this.sourceUrl,
    required this.createdAt,
  });

  SavedReminder copyWith({
    String? reminderType,
    String? watchMode,
    String? notificationWindow,
    DateTime? remindAt,
  }) {
    return SavedReminder(
      id: id,
      eventSlug: eventSlug,
      eventTitle: eventTitle,
      reminderType: reminderType ?? this.reminderType,
      watchMode: watchMode ?? this.watchMode,
      notificationWindow: notificationWindow ?? this.notificationWindow,
      remindAt: remindAt ?? this.remindAt,
      sourceUrl: sourceUrl,
      createdAt: createdAt,
    );
  }

  factory SavedReminder.fromJson(Map<String, dynamic> json) =>
      _$SavedReminderFromJson(json);

  final String id;
  final String eventSlug;
  final String eventTitle;
  final String reminderType;
  final String watchMode;
  final String notificationWindow;
  final DateTime remindAt;
  final String sourceUrl;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => _$SavedReminderToJson(this);
}

enum AppAccent { red, gold }

extension AppAccentX on AppAccent {
  String get storageValue => name;

  String get label => switch (this) {
    AppAccent.red => 'UFC Red',
    AppAccent.gold => 'Champion Gold',
  };

  Color get color => switch (this) {
    AppAccent.red => const Color(0xFFD20A0A),
    AppAccent.gold => const Color(0xFFD0A64B),
  };

  static AppAccent fromStorage(String? value) {
    return AppAccent.values.firstWhere(
      (accent) => accent.storageValue == value,
      orElse: () => AppAccent.red,
    );
  }
}

class AppPreferences {
  const AppPreferences({
    required this.themeMode,
    required this.accent,
    required this.compactCards,
    required this.selectedTabIndex,
    required this.recentSearches,
  });

  factory AppPreferences.initial() {
    return const AppPreferences(
      themeMode: ThemeMode.dark,
      accent: AppAccent.red,
      compactCards: false,
      selectedTabIndex: 0,
      recentSearches: <String>[],
    );
  }

  AppPreferences copyWith({
    ThemeMode? themeMode,
    AppAccent? accent,
    bool? compactCards,
    int? selectedTabIndex,
    List<String>? recentSearches,
  }) {
    return AppPreferences(
      themeMode: themeMode ?? this.themeMode,
      accent: accent ?? this.accent,
      compactCards: compactCards ?? this.compactCards,
      selectedTabIndex: selectedTabIndex ?? this.selectedTabIndex,
      recentSearches: recentSearches ?? this.recentSearches,
    );
  }

  factory AppPreferences.fromJson(Map<String, dynamic> json) {
    return AppPreferences(
      themeMode: ThemeMode.values.firstWhere(
        (mode) => mode.name == json['themeMode'],
        orElse: () => ThemeMode.dark,
      ),
      accent: AppAccentX.fromStorage(json['accent'] as String?),
      compactCards: json['compactCards'] as bool? ?? false,
      selectedTabIndex: (json['selectedTabIndex'] as int? ?? 0).clamp(0, 2),
      recentSearches: (json['recentSearches'] as List<dynamic>? ?? const [])
          .whereType<String>()
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .take(10)
          .toList(growable: false),
    );
  }

  final ThemeMode themeMode;
  final AppAccent accent;
  final bool compactCards;
  final int selectedTabIndex;
  final List<String> recentSearches;

  Map<String, dynamic> toJson() {
    return {
      'themeMode': themeMode.name,
      'accent': accent.storageValue,
      'compactCards': compactCards,
      'selectedTabIndex': selectedTabIndex,
      'recentSearches': recentSearches,
    };
  }
}

@JsonSerializable()
class UserSetup {
  const UserSetup({
    required this.fanName,
    required this.favoriteDivision,
    required this.favoriteFighterSlug,
  });

  factory UserSetup.fromJson(Map<String, dynamic> json) =>
      _$UserSetupFromJson(json);

  final String fanName;
  final String favoriteDivision;
  final String favoriteFighterSlug;

  Map<String, dynamic> toJson() => _$UserSetupToJson(this);
}

String encodeJsonMap(Map<String, dynamic> value) => jsonEncode(value);
