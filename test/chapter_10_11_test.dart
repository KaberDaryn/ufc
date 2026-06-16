import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ufc_app/data/models/content_models.dart';
import 'package:ufc_app/state/preferences_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Chapter 11 core models round-trip through JSON', () {
    const bout = FightBout(
      redCorner: 'Gilbert Burns',
      blueCorner: 'Mike Malott',
      division: 'Welterweight',
      isMainCard: true,
    );
    final event = Event(
      slug: 'ufc-fight-night-burns-vs-malott',
      title: 'UFC Fight Night: Burns vs Malott',
      subtitle: 'Burns and Malott headline in Canada',
      status: 'Upcoming',
      city: 'Winnipeg, Manitoba',
      venue: 'Canada Life Centre',
      date: DateTime.parse('2026-04-19T01:00:00.000Z'),
      headline:
          'Gilbert Burns and Mike Malott headline a contender-driven card.',
      summary: 'A UFC Fight Night spotlight built for serialization testing.',
      sourceUrl: 'https://www.ufc.com/event/ufc-fight-night-april-18-2026',
      watchUrl: 'https://www.ufc.com/watch',
      ticketUrl: 'https://www.ufc.com/tickets',
      imageUrl: 'https://www.ufc.com/image.jpg',
      relatedNewsSlugs: const ['burns-malott-preview'],
      mediaSlugs: const ['burns-malott-countdown'],
      bouts: const [bout],
    );
    const athlete = Athlete(
      slug: 'khamzat-chimaev',
      name: 'Khamzat Chimaev',
      nickname: 'Borz',
      division: 'Middleweight',
      status: 'Champion',
      style: 'Wrestling',
      stance: 'Orthodox',
      hometown: 'Stockholm, Sweden',
      record: '15-0-0',
      bio: 'Elite pressure fighter and current middleweight champion.',
      sourceUrl: 'https://www.ufc.com/athlete/khamzat-chimaev',
      imageUrl: 'https://www.ufc.com/chimaev.jpg',
      nextFight: 'UFC 328: Strickland',
      lastFight: 'UFC 317: Du Plessis',
      stats: {'Height': '6\'2"', 'Weight': '185 lb'},
      relatedNewsSlugs: ['chimaev-title-run'],
    );

    final boutJson = bout.toJson();
    final eventJson = event.toJson();
    final athleteJson = athlete.toJson();

    expect(FightBout.fromJson(boutJson).blueCorner, 'Mike Malott');
    expect(Event.fromJson(eventJson).bouts.single.redCorner, 'Gilbert Burns');
    expect(Event.fromJson(eventJson).date, event.date);
    expect(Athlete.fromJson(athleteJson).stats['Height'], '6\'2"');
    expect(Athlete.fromJson(athleteJson).nickname, 'Borz');
  });

  test('Chapter 11 supporting models round-trip through JSON', () {
    final reminder = SavedReminder(
      id: 'burns-malott-reminder',
      eventSlug: 'ufc-fight-night-burns-vs-malott',
      eventTitle: 'UFC Fight Night: Burns vs Malott',
      reminderType: 'Main card',
      watchMode: 'PPV + UFC Fight Pass',
      notificationWindow: '24h',
      remindAt: DateTime.utc(2026, 4, 18, 1),
      sourceUrl: 'https://www.ufc.com/event/ufc-fight-night-april-18-2026',
      createdAt: DateTime.utc(2026, 4, 10, 12),
    );
    const rankingEntry = RankingEntry(
      rank: 1,
      athleteSlug: 'islam-makhachev',
      name: 'Islam Makhachev',
      note: 'Champion',
      record: '27-1-0',
    );
    const rankingDivision = RankingDivision(
      slug: 'mens-pound-for-pound',
      title: 'Men\'s Pound-for-Pound',
      gender: 'Men',
      champion: 'Islam Makhachev',
      entries: [rankingEntry],
    );
    final rankingsFeed = RankingsFeed(
      snapshotDate: DateTime.parse('2026-04-11T00:00:00.000Z'),
      lastUpdatedLabel: 'Tuesday, Apr. 07',
      divisions: const [rankingDivision],
    );
    final homeSeed = HomeSeed(
      snapshotDate: DateTime.parse('2026-04-11T00:00:00.000Z'),
      heroSlug: 'burns-malott-preview',
      topStorySlugs: const ['burns-malott-preview'],
      featuredEventSlugs: const ['ufc-fight-night-burns-vs-malott'],
      featuredAthleteSlugs: const ['khamzat-chimaev'],
      latestNewsSlugs: const ['burns-malott-preview'],
      featuredMediaSlugs: const ['burns-malott-countdown'],
    );
    const userSetup = UserSetup(
      fanName: 'Dana',
      favoriteDivision: 'Welterweight',
      favoriteFighterSlug: 'gilbert-burns',
    );

    expect(
      SavedReminder.fromJson(reminder.toJson()).notificationWindow,
      reminder.notificationWindow,
    );
    expect(
      RankingsFeed.fromJson(
        rankingsFeed.toJson(),
      ).divisions.single.entries.single.name,
      'Islam Makhachev',
    );
    expect(HomeSeed.fromJson(homeSeed.toJson()).heroSlug, homeSeed.heroSlug);
    expect(
      UserSetup.fromJson(userSetup.toJson()).favoriteDivision,
      'Welterweight',
    );
  });

  test(
    'Chapter 10 preferences persist selected tab and recent searches',
    () async {
      SharedPreferences.setMockInitialValues({});

      final controller = await PreferencesController.bootstrap();
      expect(controller.state.selectedTabIndex, 0);
      expect(controller.state.recentSearches, isEmpty);

      await controller.setSelectedTabIndex(2);
      await controller.addRecentSearch('Chimaev');
      await controller.addRecentSearch('Burns vs Malott');
      await controller.addRecentSearch('chimaev');

      final reloaded = await PreferencesController.bootstrap();
      expect(reloaded.state.selectedTabIndex, 2);
      expect(reloaded.state.recentSearches, ['chimaev', 'Burns vs Malott']);

      await reloaded.removeRecentSearch('chimaev');
      expect(reloaded.state.recentSearches, ['Burns vs Malott']);

      await reloaded.clearRecentSearches();
      expect(reloaded.state.recentSearches, isEmpty);
    },
  );

  test('AppPreferences serializes chapter 10 fields', () {
    const preferences = AppPreferences(
      themeMode: ThemeMode.dark,
      accent: AppAccent.red,
      compactCards: false,
      selectedTabIndex: 1,
      recentSearches: ['Alex Pereira', 'Ilia Topuria'],
    );

    final decoded = AppPreferences.fromJson(preferences.toJson());

    expect(decoded.selectedTabIndex, 1);
    expect(decoded.recentSearches, ['Alex Pereira', 'Ilia Topuria']);
  });
}
