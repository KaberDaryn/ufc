// Chapter 18: Golden Tests
//
// This file demonstrates golden testing, as taught in Flutter Apprentice
// Chapter 18 ("Understanding Golden Tests" and "Writing a Golden Test").
//
// A golden test captures a screenshot of a widget and saves it as a PNG
// "golden" image.  On every subsequent run the widget is re-rendered and
// compared pixel-by-pixel against that golden image.  Any unintentional
// visual change causes the test to fail.
//
// golden_toolkit (golden_toolkit: ^0.15.0) builds on flutter_test's built-in
// matchesGoldenFile() to add:
//   • testGoldens()   – like testWidgets() but with golden assertions
//   • GoldenBuilder   – grid/column layout for multi-scenario comparison
//   • loadAppFonts()  – ensures custom fonts render consistently
//
// ─── First-time setup ────────────────────────────────────────────────────────
//
//   1. Add to pubspec.yaml dev_dependencies:
//        golden_toolkit: ^0.15.0
//
//   2. Create dart_test.yaml in the project root (already provided).
//
//   3. Generate the golden PNG files by running:
//        flutter test --update-goldens test/chapter_18_golden_test.dart
//
//   4. Subsequent runs without --update-goldens will COMPARE against those PNGs.
//
// ─── Running golden tests only ────────────────────────────────────────────────
//
//   flutter test --tags golden
//
// ─── Updating goldens after intentional UI changes ───────────────────────────
//
//   flutter test --update-goldens
//
// Topics covered:
// - testGoldens() from golden_toolkit
// - GoldenBuilder.grid() with multiple scenarios
// - GoldenBuilder.column() for single-column layouts
// - matchesGoldenFile() assertion
// - loadAppFonts() for font consistency
// - Multi-scenario grids (even/odd row, checked/unchecked)

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_toolkit/golden_toolkit.dart';
import 'package:ufc_app/data/models/content_models.dart';
import 'package:ufc_app/widgets/ufc_widgets.dart';

// ---------------------------------------------------------------------------
// Fixtures
// ---------------------------------------------------------------------------

const _testAthlete = Athlete(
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
  relatedNewsSlugs: [],
);

NewsArticle get _testArticle => NewsArticle(
      slug: 'ufc-327-recap',
      title: 'UFC 327 Recap',
      subtitle: 'Prochazka retains the light-heavyweight title',
      category: 'News',
      publishedAt: DateTime.utc(2026, 4, 12),
      summary: 'A dominant performance from the champion.',
      sourceUrl: 'https://www.ufc.com/news/ufc-327-recap',
    );

Event get _testEvent => Event(
      slug: 'ufc-327',
      title: 'UFC 327',
      subtitle: 'Prochazka vs Ulberg',
      status: 'Upcoming',
      city: 'Las Vegas',
      venue: 'T-Mobile Arena',
      date: DateTime.utc(2099, 6, 7),
      headline: 'Main event: Prochazka vs Ulberg',
      summary: 'Light heavyweight championship bout.',
      sourceUrl: 'https://www.ufc.com/event/ufc-327',
      watchUrl: 'https://espn.com',
      ticketUrl: 'https://ticketmaster.com',
      relatedNewsSlugs: const [],
      mediaSlugs: const [],
      bouts: const [],
    );

const _testEntry = RankingEntry(
  rank: 1,
  athleteSlug: 'islam-makhachev',
  name: 'Islam Makhachev',
  note: null,
  record: '27-1-0',
);

// ---------------------------------------------------------------------------
// Helper – wraps a widget in a realistic app environment for golden capture
// ---------------------------------------------------------------------------

Widget _wrapDark(Widget child) {
  return MaterialApp(
    theme: ThemeData.dark(),
    debugShowCheckedModeBanner: false,
    home: Scaffold(backgroundColor: const Color(0xFF121212), body: child),
  );
}

Widget _wrapLight(Widget child) {
  return MaterialApp(
    theme: ThemeData.light(),
    debugShowCheckedModeBanner: false,
    home: Scaffold(body: child),
  );
}

// ---------------------------------------------------------------------------
// Golden tests
// ---------------------------------------------------------------------------

void main() {
  // loadAppFonts() is provided by golden_toolkit.  It ensures that any custom
  // fonts declared in pubspec.yaml are loaded before the golden images are
  // captured, so the rendered text is identical on every machine.
  setUpAll(() async {
    await loadAppFonts();
  });

  // ── 1. StatTile ──────────────────────────────────────────────────────────
  //
  // GoldenBuilder.grid() captures four variations in a 2-column grid.
  // This mirrors the IngredientCard example in Chapter 18 where the book
  // tests even/odd row and checked/unchecked combinations.

  group('Golden Tests – StatTile', () {
    testGoldens('stat_tile_scenarios', (tester) async {
      // Arrange – build a 2-column grid with multiple scenarios
      final builder = GoldenBuilder.grid(columns: 2, widthToHeightRatio: 1.5)
        ..addScenario(
          'Label + numeric value',
          const StatTile(label: 'Strikes', value: '3.68'),
        )
        ..addScenario(
          'Long label',
          const StatTile(label: 'Significant Strikes Per Min', value: '4.2'),
        )
        ..addScenario(
          'Empty value',
          const StatTile(label: 'KO Rate', value: ''),
        )
        ..addScenario(
          'Percentage value',
          const StatTile(label: 'Str Accuracy', value: '52%'),
        );

      // Act – pump the grid widget
      await tester.pumpWidgetBuilder(
        builder.build(),
        wrapper: (child) => _wrapDark(child),
        surfaceSize: const Size(480, 320),
      );

      // Assert – compare against the golden PNG file
      await screenMatchesGolden(tester, 'stat_tile_scenarios');
    });
  });

  // ── 2. UfcSectionHeader ──────────────────────────────────────────────────

  group('Golden Tests – UfcSectionHeader', () {
    testGoldens('section_header_scenarios', (tester) async {
      // Arrange – column layout for header variations
      final builder = GoldenBuilder.column()
        ..addScenario(
          'Kicker + Title only',
          const SizedBox(
            width: 380,
            child: UfcSectionHeader(kicker: 'Latest', title: 'News Updates'),
          ),
        )
        ..addScenario(
          'With action button',
          SizedBox(
            width: 380,
            child: UfcSectionHeader(
              kicker: 'Events',
              title: 'Upcoming Fights',
              actionLabel: 'See all',
              onAction: () {},
            ),
          ),
        )
        ..addScenario(
          'Rankings header',
          const SizedBox(
            width: 380,
            child: UfcSectionHeader(
              kicker: 'Rankings',
              title: 'Pound For Pound',
            ),
          ),
        );

      // Act
      await tester.pumpWidgetBuilder(
        builder.build(),
        wrapper: (child) => _wrapDark(child),
        surfaceSize: const Size(420, 360),
      );

      // Assert
      await screenMatchesGolden(tester, 'section_header_scenarios');
    });
  });

  // ── 3. UfcEmptyState ─────────────────────────────────────────────────────
  // surfaceSize height = 2 scenarios × (300px + ~55px label/padding) + 32px outer = ~742 → 800

  group('Golden Tests – UfcEmptyState', () {
    testGoldens('empty_state_scenarios', (tester) async {
      // Arrange – two scenarios: with and without action button
      final builder = GoldenBuilder.column()
        ..addScenario(
          'No action button',
          const SizedBox(
            width: 380,
            height: 300,
            child: UfcEmptyState(
              title: 'No Results',
              message: 'Try a different search term.',
            ),
          ),
        )
        ..addScenario(
          'With action button',
          SizedBox(
            width: 380,
            height: 300,
            child: UfcEmptyState(
              title: 'No Favorites',
              message: 'Save your favourite fighters to see them here.',
              actionLabel: 'Browse Athletes',
              onAction: () {},
            ),
          ),
        );

      // Act
      await tester.pumpWidgetBuilder(
        builder.build(),
        wrapper: (child) => _wrapDark(child),
        surfaceSize: const Size(420, 800),  // 2 × 300px scenarios + labels + padding
      );

      // Assert
      await screenMatchesGolden(tester, 'empty_state_scenarios');
    });
  });

  // ── 4. RankingRow ────────────────────────────────────────────────────────
  // surfaceSize height = 3 scenarios × (56px ListTile + ~55px) + 32px = ~533 → 560

  group('Golden Tests – RankingRow', () {
    testGoldens('ranking_row_scenarios', (tester) async {
      // Arrange – column with tappable and non-tappable rows
      final builder = GoldenBuilder.column()
        ..addScenario(
          'Without onTap (no arrow)',
          const SizedBox(
            width: 380,
            child: RankingRow(entry: _testEntry),
          ),
        )
        ..addScenario(
          'With onTap (shows arrow)',
          SizedBox(
            width: 380,
            child: RankingRow(entry: _testEntry, onTap: () {}),
          ),
        )
        ..addScenario(
          'Champion rank #1',
          const SizedBox(
            width: 380,
            child: RankingRow(
              entry: RankingEntry(
                rank: 1,
                athleteSlug: 'alex-pereira',
                name: 'Alex Pereira',
                note: 'C',
                record: '12-2-0',
              ),
            ),
          ),
        );

      // Act
      await tester.pumpWidgetBuilder(
        builder.build(),
        wrapper: (child) => _wrapDark(child),
        surfaceSize: const Size(420, 560),  // 3 × ~56px ListTile + labels + padding
      );

      // Assert
      await screenMatchesGolden(tester, 'ranking_row_scenarios');
    });
  });

  // ── 5. StoryCard – dark vs light theme ───────────────────────────────────
  //
  // Chapter 18 specifically tests widgets in light theme golden tests.
  // Here we capture both dark and light to demonstrate theme regression.
  // surfaceSize height = 1 scenario × (440px + ~55px) + 32px = ~527 → 560

  group('Golden Tests – StoryCard', () {
    testGoldens('story_card_dark_theme', (tester) async {
      // Arrange
      final builder = GoldenBuilder.column()
        ..addScenario(
          'Dark theme',
          SizedBox(
            width: 320,
            height: 440,
            child: StoryCard(article: _testArticle, onTap: () {}),
          ),
        );

      // Act
      await tester.pumpWidgetBuilder(
        builder.build(),
        wrapper: (child) => _wrapDark(child),
        surfaceSize: const Size(360, 560),  // 1 × 440px + label + padding
      );

      // Assert
      await screenMatchesGolden(tester, 'story_card_dark_theme');
    });

    testGoldens('story_card_light_theme', (tester) async {
      // Arrange – Chapter 18 book example uses light theme golden tests
      final builder = GoldenBuilder.column()
        ..addScenario(
          'Light theme',
          SizedBox(
            width: 320,
            height: 440,
            child: StoryCard(article: _testArticle, onTap: () {}),
          ),
        );

      // Act
      await tester.pumpWidgetBuilder(
        builder.build(),
        wrapper: (child) => _wrapLight(child),
        surfaceSize: const Size(360, 560),  // 1 × 440px + label + padding
      );

      // Assert
      await screenMatchesGolden(tester, 'story_card_light_theme');
    });
  });

  // ── 6. EventCard ─────────────────────────────────────────────────────────
  // EventCard renders date, venue, status badges — height varies.
  // Overflow was 156px at h=264 → need ≥ 420 content → surfaceSize h = 500

  group('Golden Tests – EventCard', () {
    testGoldens('event_card_scenarios', (tester) async {
      // Arrange
      final builder = GoldenBuilder.column()
        ..addScenario(
          'Upcoming event',
          SizedBox(
            width: 380,
            child: EventCard(event: _testEvent, onTap: () {}),
          ),
        );

      // Act
      await tester.pumpWidgetBuilder(
        builder.build(),
        wrapper: (child) => _wrapDark(child),
        surfaceSize: const Size(420, 500),  // EventCard intrinsic height + label + padding
      );

      // Assert
      await screenMatchesGolden(tester, 'event_card_scenarios');
    });
  });

  // ── 7. AthleteCard ───────────────────────────────────────────────────────
  // AthleteCard is tall (stats rows, bio, etc.).
  // Overflow was 544px at h=344 → need ≥ 888 content → surfaceSize h = 1000

  group('Golden Tests – AthleteCard', () {
    testGoldens('athlete_card_scenarios', (tester) async {
      // Arrange
      final builder = GoldenBuilder.column()
        ..addScenario(
          'With nickname',
          SizedBox(
            width: 380,
            child: AthleteCard(athlete: _testAthlete, onTap: () {}),
          ),
        )
        ..addScenario(
          'Without nickname',
          SizedBox(
            width: 380,
            child: AthleteCard(
              athlete: const Athlete(
                slug: 'max-holloway',
                name: 'Max Holloway',
                nickname: 'Blessed',
                division: 'Featherweight',
                status: 'Active',
                style: 'Boxing',
                stance: 'Orthodox',
                hometown: 'Waianae, Hawaii',
                record: '26-7-0',
                bio: 'Former featherweight champion.',
                sourceUrl: 'https://www.ufc.com/athlete/max-holloway',
                nextFight: 'TBD',
                lastFight: 'UFC BMF',
                stats: {},
                relatedNewsSlugs: [],
              ),
              onTap: () {},
            ),
          ),
        );

      // Act
      await tester.pumpWidgetBuilder(
        builder.build(),
        wrapper: (child) => _wrapDark(child),
        surfaceSize: const Size(420, 1000),  // 2 tall AthleteCards + labels + padding
      );

      // Assert
      await screenMatchesGolden(tester, 'athlete_card_scenarios');
    });
  });

  // ── 8. UfcPageContainer ──────────────────────────────────────────────────
  // surfaceSize height = 2 × (100px + ~55px) + 32px = ~342 → 400

  group('Golden Tests – UfcPageContainer', () {
    testGoldens('page_container_scenarios', (tester) async {
      // Arrange
      final builder = GoldenBuilder.column()
        ..addScenario(
          'Default padding',
          const SizedBox(
            width: 380,
            height: 100,
            child: UfcPageContainer(
              child: Text('Default padding content',
                  style: TextStyle(color: Colors.white)),
            ),
          ),
        )
        ..addScenario(
          'Custom padding (32)',
          const SizedBox(
            width: 380,
            height: 100,
            child: UfcPageContainer(
              padding: EdgeInsets.all(32),
              child: Text('Custom padding content',
                  style: TextStyle(color: Colors.white)),
            ),
          ),
        );

      // Act
      await tester.pumpWidgetBuilder(
        builder.build(),
        wrapper: (child) => _wrapDark(child),
        surfaceSize: const Size(420, 400),  // 2 × 100px + labels + padding
      );

      // Assert
      await screenMatchesGolden(tester, 'page_container_scenarios');
    });
  });
}
