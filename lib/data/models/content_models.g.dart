// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'content_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NewsArticle _$NewsArticleFromJson(Map<String, dynamic> json) => NewsArticle(
  slug: json['slug'] as String,
  title: json['title'] as String,
  subtitle: json['subtitle'] as String,
  category: json['category'] as String,
  publishedAt: DateTime.parse(json['publishedAt'] as String),
  summary: json['summary'] as String,
  sourceUrl: json['sourceUrl'] as String,
  imageUrl: json['imageUrl'] as String?,
);

Map<String, dynamic> _$NewsArticleToJson(NewsArticle instance) =>
    <String, dynamic>{
      'slug': instance.slug,
      'title': instance.title,
      'subtitle': instance.subtitle,
      'category': instance.category,
      'publishedAt': instance.publishedAt.toIso8601String(),
      'summary': instance.summary,
      'sourceUrl': instance.sourceUrl,
      'imageUrl': instance.imageUrl,
    };

FightBout _$FightBoutFromJson(Map<String, dynamic> json) => FightBout(
  redCorner: json['redCorner'] as String,
  blueCorner: json['blueCorner'] as String,
  division: json['division'] as String,
  isMainCard: json['isMainCard'] as bool? ?? false,
);

Map<String, dynamic> _$FightBoutToJson(FightBout instance) => <String, dynamic>{
  'redCorner': instance.redCorner,
  'blueCorner': instance.blueCorner,
  'division': instance.division,
  'isMainCard': instance.isMainCard,
};

Event _$EventFromJson(Map<String, dynamic> json) => Event(
  slug: json['slug'] as String,
  title: json['title'] as String,
  subtitle: json['subtitle'] as String,
  status: json['status'] as String,
  city: json['city'] as String,
  venue: json['venue'] as String,
  date: DateTime.parse(json['date'] as String),
  headline: json['headline'] as String,
  summary: json['summary'] as String,
  sourceUrl: json['sourceUrl'] as String,
  watchUrl: json['watchUrl'] as String,
  ticketUrl: json['ticketUrl'] as String,
  relatedNewsSlugs: (json['relatedNewsSlugs'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  mediaSlugs: (json['mediaSlugs'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  bouts: (json['bouts'] as List<dynamic>)
      .map((e) => FightBout.fromJson(e as Map<String, dynamic>))
      .toList(),
  imageUrl: json['imageUrl'] as String?,
);

Map<String, dynamic> _$EventToJson(Event instance) => <String, dynamic>{
  'slug': instance.slug,
  'title': instance.title,
  'subtitle': instance.subtitle,
  'status': instance.status,
  'city': instance.city,
  'venue': instance.venue,
  'date': instance.date.toIso8601String(),
  'headline': instance.headline,
  'summary': instance.summary,
  'sourceUrl': instance.sourceUrl,
  'watchUrl': instance.watchUrl,
  'ticketUrl': instance.ticketUrl,
  'imageUrl': instance.imageUrl,
  'relatedNewsSlugs': instance.relatedNewsSlugs,
  'mediaSlugs': instance.mediaSlugs,
  'bouts': instance.bouts.map((e) => e.toJson()).toList(),
};

Athlete _$AthleteFromJson(Map<String, dynamic> json) => Athlete(
  slug: json['slug'] as String,
  name: json['name'] as String,
  nickname: json['nickname'] as String?,
  division: json['division'] as String,
  status: json['status'] as String,
  style: json['style'] as String,
  stance: json['stance'] as String,
  hometown: json['hometown'] as String,
  record: json['record'] as String,
  bio: json['bio'] as String,
  sourceUrl: json['sourceUrl'] as String,
  nextFight: json['nextFight'] as String,
  lastFight: json['lastFight'] as String,
  stats: Map<String, String>.from(json['stats'] as Map),
  relatedNewsSlugs: (json['relatedNewsSlugs'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  imageUrl: json['imageUrl'] as String?,
);

Map<String, dynamic> _$AthleteToJson(Athlete instance) => <String, dynamic>{
  'slug': instance.slug,
  'name': instance.name,
  'nickname': instance.nickname,
  'division': instance.division,
  'status': instance.status,
  'style': instance.style,
  'stance': instance.stance,
  'hometown': instance.hometown,
  'record': instance.record,
  'bio': instance.bio,
  'sourceUrl': instance.sourceUrl,
  'imageUrl': instance.imageUrl,
  'nextFight': instance.nextFight,
  'lastFight': instance.lastFight,
  'stats': instance.stats,
  'relatedNewsSlugs': instance.relatedNewsSlugs,
};

RankingEntry _$RankingEntryFromJson(Map<String, dynamic> json) => RankingEntry(
  rank: (json['rank'] as num).toInt(),
  athleteSlug: json['athleteSlug'] as String,
  name: json['name'] as String,
  note: json['note'] as String?,
  record: json['record'] as String?,
);

Map<String, dynamic> _$RankingEntryToJson(RankingEntry instance) =>
    <String, dynamic>{
      'rank': instance.rank,
      'athleteSlug': instance.athleteSlug,
      'name': instance.name,
      'record': instance.record,
      'note': instance.note,
    };

RankingDivision _$RankingDivisionFromJson(Map<String, dynamic> json) =>
    RankingDivision(
      slug: json['slug'] as String,
      title: json['title'] as String,
      gender: json['gender'] as String,
      champion: json['champion'] as String,
      entries: (json['entries'] as List<dynamic>)
          .map((e) => RankingEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$RankingDivisionToJson(RankingDivision instance) =>
    <String, dynamic>{
      'slug': instance.slug,
      'title': instance.title,
      'gender': instance.gender,
      'champion': instance.champion,
      'entries': instance.entries.map((e) => e.toJson()).toList(),
    };

RankingsFeed _$RankingsFeedFromJson(Map<String, dynamic> json) => RankingsFeed(
  snapshotDate: DateTime.parse(json['snapshotDate'] as String),
  lastUpdatedLabel: json['lastUpdatedLabel'] as String,
  divisions: (json['divisions'] as List<dynamic>)
      .map((e) => RankingDivision.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$RankingsFeedToJson(RankingsFeed instance) =>
    <String, dynamic>{
      'snapshotDate': instance.snapshotDate.toIso8601String(),
      'lastUpdatedLabel': instance.lastUpdatedLabel,
      'divisions': instance.divisions.map((e) => e.toJson()).toList(),
    };

MediaItem _$MediaItemFromJson(Map<String, dynamic> json) => MediaItem(
  slug: json['slug'] as String,
  title: json['title'] as String,
  label: json['label'] as String,
  duration: json['duration'] as String,
  type: json['type'] as String,
  summary: json['summary'] as String,
  sourceUrl: json['sourceUrl'] as String,
  imageUrl: json['imageUrl'] as String?,
);

Map<String, dynamic> _$MediaItemToJson(MediaItem instance) => <String, dynamic>{
  'slug': instance.slug,
  'title': instance.title,
  'label': instance.label,
  'duration': instance.duration,
  'type': instance.type,
  'summary': instance.summary,
  'sourceUrl': instance.sourceUrl,
  'imageUrl': instance.imageUrl,
};

HomeSeed _$HomeSeedFromJson(Map<String, dynamic> json) => HomeSeed(
  snapshotDate: DateTime.parse(json['snapshotDate'] as String),
  heroSlug: json['heroSlug'] as String,
  topStorySlugs: (json['topStorySlugs'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  featuredEventSlugs: (json['featuredEventSlugs'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  featuredAthleteSlugs: (json['featuredAthleteSlugs'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  latestNewsSlugs: (json['latestNewsSlugs'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  featuredMediaSlugs: (json['featuredMediaSlugs'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
);

Map<String, dynamic> _$HomeSeedToJson(HomeSeed instance) => <String, dynamic>{
  'snapshotDate': instance.snapshotDate.toIso8601String(),
  'heroSlug': instance.heroSlug,
  'topStorySlugs': instance.topStorySlugs,
  'featuredEventSlugs': instance.featuredEventSlugs,
  'featuredAthleteSlugs': instance.featuredAthleteSlugs,
  'latestNewsSlugs': instance.latestNewsSlugs,
  'featuredMediaSlugs': instance.featuredMediaSlugs,
};

SavedReminder _$SavedReminderFromJson(Map<String, dynamic> json) =>
    SavedReminder(
      id: json['id'] as String,
      eventSlug: json['eventSlug'] as String,
      eventTitle: json['eventTitle'] as String,
      reminderType: json['reminderType'] as String,
      watchMode: json['watchMode'] as String,
      notificationWindow: json['notificationWindow'] as String,
      remindAt: DateTime.parse(json['remindAt'] as String),
      sourceUrl: json['sourceUrl'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$SavedReminderToJson(SavedReminder instance) =>
    <String, dynamic>{
      'id': instance.id,
      'eventSlug': instance.eventSlug,
      'eventTitle': instance.eventTitle,
      'reminderType': instance.reminderType,
      'watchMode': instance.watchMode,
      'notificationWindow': instance.notificationWindow,
      'remindAt': instance.remindAt.toIso8601String(),
      'sourceUrl': instance.sourceUrl,
      'createdAt': instance.createdAt.toIso8601String(),
    };

UserSetup _$UserSetupFromJson(Map<String, dynamic> json) => UserSetup(
  fanName: json['fanName'] as String,
  favoriteDivision: json['favoriteDivision'] as String,
  favoriteFighterSlug: json['favoriteFighterSlug'] as String,
);

Map<String, dynamic> _$UserSetupToJson(UserSetup instance) => <String, dynamic>{
  'fanName': instance.fanName,
  'favoriteDivision': instance.favoriteDivision,
  'favoriteFighterSlug': instance.favoriteFighterSlug,
};
