// Chapter 17: Introduction to Testing
//
// This file demonstrates unit testing concepts applied to the UFC app.
// Unit tests focus on individual classes and functions in isolation,
// verifying business logic without requiring a running app or device.
//
// Topics covered:
// - Why testing matters (error identification, regression prevention, confidence)
// - Unit tests vs widget tests vs integration tests
// - Arrange–Act–Assert (AAA) pattern
// - Grouping tests with group()
// - Testing model instantiation, computed properties, and JSON round-trips
// - Testing copyWith behaviour on AppPreferences
// - Testing SearchFilters logic

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ufc_app/data/models/content_models.dart';

void main() {
  // ---------------------------------------------------------------------------
  // NewsArticle – model instantiation & JSON serialisation
  // ---------------------------------------------------------------------------
  group('NewsArticle', () {
    // A reusable fixture that every test in this group can reference.
    final testArticle = NewsArticle(
      slug: 'ufc-327-recap',
      title: 'UFC 327 Recap',
      subtitle: 'Prochazka retains the light-heavyweight title',
      category: 'News',
      publishedAt: DateTime.utc(2026, 4, 12, 22, 0),
      summary: 'Prochazka put on a dominant performance to retain his title.',
      sourceUrl: 'https://www.ufc.com/news/ufc-327-recap',
    );

    test('can instantiate with required fields', () {
      // Arrange – already done above via the fixture.
      // Act  – accessing a required field.
      final title = testArticle.title;
      // Assert – the value is what we expect.
      expect(title, 'UFC 327 Recap');
    });

    test('imageUrl defaults to null when not provided', () {
      // Arrange & Act – use the fixture without an imageUrl.
      // Assert – optional field is null.
      expect(testArticle.imageUrl, isNull);
    });

    test('toJson / fromJson round-trip preserves all fields', () {
      // Arrange
      final json = testArticle.toJson();

      // Act
      final decoded = NewsArticle.fromJson(json);

      // Assert
      expect(decoded.slug, testArticle.slug);
      expect(decoded.title, testArticle.title);
      expect(decoded.category, testArticle.category);
      expect(decoded.publishedAt, testArticle.publishedAt);
      expect(decoded.imageUrl, isNull);
    });
  });

  // ---------------------------------------------------------------------------
  // FightBout – isMainCard flag and JSON
  // ---------------------------------------------------------------------------
  group('FightBout', () {
    test('can instantiate with all fields', () {
      // Arrange & Act
      const bout = FightBout(
        redCorner: 'Islam Makhachev',
        blueCorner: 'Dustin Poirier',
        division: 'Lightweight',
        isMainCard: true,
      );

      // Assert
      expect(bout.redCorner, 'Islam Makhachev');
      expect(bout.blueCorner, 'Dustin Poirier');
      expect(bout.isMainCard, isTrue);
    });

    test('toJson preserves isMainCard flag', () {
      // Arrange
      const bout = FightBout(
        redCorner: "Sean O'Malley",
        blueCorner: 'Merab Dvalishvili',
        division: 'Bantamweight',
        isMainCard: false,
      );

      // Act
      final json = bout.toJson();

      // Assert
      expect(json['isMainCard'], isFalse);
    });

    test('fromJson round-trip restores all fields', () {
      // Arrange
      const original = FightBout(
        redCorner: 'Alex Pereira',
        blueCorner: 'Jiri Prochazka',
        division: 'Light Heavyweight',
        isMainCard: true,
      );
      final json = original.toJson();

      // Act
      final restored = FightBout.fromJson(json);

      // Assert
      expect(restored.redCorner, original.redCorner);
      expect(restored.blueCorner, original.blueCorner);
      expect(restored.division, original.division);
      expect(restored.isMainCard, original.isMainCard);
    });
  });

  // ---------------------------------------------------------------------------
  // Event – computed properties (isPast / computedStatus)
  // ---------------------------------------------------------------------------
  group('Event', () {
    Event makeEvent({required DateTime date, String status = 'Upcoming'}) {
      return Event(
        slug: 'test-event',
        title: 'Test Event',
        subtitle: 'Subtitle',
        status: status,
        city: 'Las Vegas',
        venue: 'T-Mobile Arena',
        date: date,
        headline: 'Headline',
        summary: 'Summary',
        sourceUrl: 'https://ufc.com',
        watchUrl: 'https://espn.com',
        ticketUrl: 'https://ticketmaster.com',
        relatedNewsSlugs: const [],
        mediaSlugs: const [],
        bouts: const [],
      );
    }

    test('isPast returns true for a date in the past', () {
      // Arrange
      final pastEvent = makeEvent(
        date: DateTime.utc(2020, 1, 1),
      );

      // Act & Assert
      expect(pastEvent.isPast, isTrue);
    });

    test('isPast returns false for a date in the future', () {
      // Arrange
      final futureEvent = makeEvent(
        date: DateTime.utc(2099, 12, 31),
      );

      // Act & Assert
      expect(futureEvent.isPast, isFalse);
    });

    test('computedStatus returns "Past" for past events regardless of status field', () {
      // Arrange
      final pastEvent = makeEvent(
        date: DateTime.utc(2020, 6, 6),
        status: 'Upcoming',
      );

      // Act
      final status = pastEvent.computedStatus;

      // Assert – business rule: past events show "Past", not the stored status.
      expect(status, 'Past');
    });

    test('computedStatus returns stored status for future events', () {
      // Arrange
      final upcomingEvent = makeEvent(
        date: DateTime.utc(2099, 6, 6),
        status: 'Tickets Available',
      );

      // Act & Assert
      expect(upcomingEvent.computedStatus, 'Tickets Available');
    });
  });

  // ---------------------------------------------------------------------------
  // Athlete – optional fields and JSON serialisation
  // ---------------------------------------------------------------------------
  group('Athlete', () {
    const testAthlete = Athlete(
      slug: 'islam-makhachev',
      name: 'Islam Makhachev',
      nickname: 'The Machine',
      division: 'Lightweight',
      status: 'Active',
      style: 'Grappling',
      stance: 'Orthodox',
      hometown: 'Makhachkala, Russia',
      record: '27-1-0',
      bio: 'Reigning UFC Lightweight Champion.',
      sourceUrl: 'https://www.ufc.com/athlete/islam-makhachev',
      nextFight: 'TBD',
      lastFight: 'UFC 313',
      stats: {'SLpM': '3.68', 'StrAcc': '52%'},
      relatedNewsSlugs: ['makhachev-wins-ufc-302'],
    );

    test('can instantiate and access name', () {
      expect(testAthlete.name, 'Islam Makhachev');
    });

    test('nickname is preserved when provided', () {
      expect(testAthlete.nickname, 'The Machine');
    });

    test('imageUrl defaults to null when not provided', () {
      expect(testAthlete.imageUrl, isNull);
    });

    test('stats map contains expected keys', () {
      expect(testAthlete.stats, containsPair('SLpM', '3.68'));
    });

    test('toJson / fromJson round-trip preserves record and division', () {
      // Arrange
      final json = testAthlete.toJson();

      // Act
      final restored = Athlete.fromJson(json);

      // Assert
      expect(restored.slug, testAthlete.slug);
      expect(restored.record, testAthlete.record);
      expect(restored.division, testAthlete.division);
      expect(restored.nickname, testAthlete.nickname);
    });
  });

  // ---------------------------------------------------------------------------
  // AppPreferences – factory, copyWith, JSON round-trip
  // ---------------------------------------------------------------------------
  group('AppPreferences', () {
    test('initial() creates preferences with sensible defaults', () {
      // Act
      final prefs = AppPreferences.initial();

      // Assert
      expect(prefs.themeMode, ThemeMode.dark);
      expect(prefs.accent, AppAccent.red);
      expect(prefs.compactCards, isFalse);
      expect(prefs.selectedTabIndex, 0);
      expect(prefs.recentSearches, isEmpty);
    });

    test('copyWith changes only the specified field', () {
      // Arrange
      final original = AppPreferences.initial();

      // Act
      final updated = original.copyWith(compactCards: true);

      // Assert – only compactCards changed.
      expect(updated.compactCards, isTrue);
      expect(updated.themeMode, original.themeMode);
      expect(updated.accent, original.accent);
      expect(updated.selectedTabIndex, original.selectedTabIndex);
    });

    test('copyWith with accent updates the accent colour', () {
      // Arrange
      final original = AppPreferences.initial();

      // Act
      final updated = original.copyWith(accent: AppAccent.gold);

      // Assert
      expect(updated.accent, AppAccent.gold);
      expect(updated.themeMode, original.themeMode);
    });

    test('toJson / fromJson round-trip preserves themeMode and accent', () {
      // Arrange
      final prefs = AppPreferences.initial().copyWith(
        themeMode: ThemeMode.light,
        accent: AppAccent.gold,
        compactCards: true,
        selectedTabIndex: 2,
        recentSearches: ['Makhachev', 'O\'Malley'],
      );

      // Act
      final json = prefs.toJson();
      final restored = AppPreferences.fromJson(json);

      // Assert
      expect(restored.themeMode, ThemeMode.light);
      expect(restored.accent, AppAccent.gold);
      expect(restored.compactCards, isTrue);
      expect(restored.selectedTabIndex, 2);
      expect(restored.recentSearches, ['Makhachev', 'O\'Malley']);
    });

    test('fromJson clamps selectedTabIndex to valid range', () {
      // Arrange – index 99 is out of range; fromJson should clamp it.
      final json = AppPreferences.initial().toJson()
        ..['selectedTabIndex'] = 99;

      // Act
      final restored = AppPreferences.fromJson(json);

      // Assert – clamped to max 2.
      expect(restored.selectedTabIndex, lessThanOrEqualTo(2));
    });

    test('fromJson trims and limits recentSearches to 10 items', () {
      // Arrange – provide 12 search strings (two over the limit).
      final json = AppPreferences.initial().toJson()
        ..['recentSearches'] = List.generate(12, (i) => 'search_$i');

      // Act
      final restored = AppPreferences.fromJson(json);

      // Assert – no more than 10 items are kept.
      expect(restored.recentSearches.length, lessThanOrEqualTo(10));
    });
  });

  // ---------------------------------------------------------------------------
  // SearchFilters – copyWith and type-based defaults
  // ---------------------------------------------------------------------------
  group('SearchFilters', () {
    test('default constructor produces empty query', () {
      // Act
      const filters = SearchFilters();

      // Assert
      expect(filters.query, isEmpty);
      expect(filters.type, SearchType.all);
    });

    test('copyWith updates query while preserving other fields', () {
      // Arrange
      const original = SearchFilters(type: SearchType.athletes);

      // Act
      final updated = original.copyWith(query: 'Jon Jones');

      // Assert
      expect(updated.query, 'Jon Jones');
      expect(updated.type, SearchType.athletes);
    });

    test('copyWith can switch SearchType', () {
      // Arrange
      const original = SearchFilters();

      // Act
      final updated = original.copyWith(type: SearchType.events);

      // Assert
      expect(updated.type, SearchType.events);
      expect(updated.query, original.query);
    });
  });

  // ---------------------------------------------------------------------------
  // UserSetup – instantiation and JSON
  // ---------------------------------------------------------------------------
  group('UserSetup', () {
    test('can instantiate with required fields', () {
      // Arrange & Act
      const setup = UserSetup(
        fanName: 'Alex',
        favoriteDivision: 'Lightweight',
        favoriteFighterSlug: 'islam-makhachev',
      );

      // Assert
      expect(setup.fanName, 'Alex');
      expect(setup.favoriteFighterSlug, 'islam-makhachev');
    });

    test('toJson / fromJson round-trip is lossless', () {
      // Arrange
      const setup = UserSetup(
        fanName: 'Maria',
        favoriteDivision: 'Strawweight',
        favoriteFighterSlug: 'weili-zhang',
      );
      final json = setup.toJson();

      // Act
      final restored = UserSetup.fromJson(json);

      // Assert
      expect(restored.fanName, setup.fanName);
      expect(restored.favoriteDivision, setup.favoriteDivision);
      expect(restored.favoriteFighterSlug, setup.favoriteFighterSlug);
    });
  });
}
