// Chapter 18: Widget Testing
//
// Widget tests verify that UI components look and behave as expected,
// running entirely in a test environment without a real device.
//
// Topics covered:
// - testWidgets() and WidgetTester
// - Pumping widgets with pumpWidget() and pumpAndSettle()
// - Finding widgets with find.text(), find.byType(), find.byIcon()
// - Assertions with expect(), findsOneWidget, findsNothing
// - Simulating user interaction with tester.tap() and tester.pump()
// - Setting a realistic screen size with setSurfaceSize()

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ufc_app/data/models/content_models.dart';
import 'package:ufc_app/widgets/ufc_widgets.dart';

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

/// Wraps [child] in a MaterialApp with a fixed 390×844 surface (iPhone 14).
/// Using setSurfaceSize gives widgets a realistic screen to lay out in.
Widget _wrap(Widget child) {
  return MaterialApp(
    theme: ThemeData.dark(),
    home: Scaffold(body: child),
  );
}

Future<void> _pump(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(_wrap(child));
  await tester.pumpAndSettle();
}

// ---------------------------------------------------------------------------
// Fixtures
// ---------------------------------------------------------------------------

NewsArticle get _testArticle => NewsArticle(
      slug: 'ufc-327-recap',
      title: 'UFC 327 Recap',
      subtitle: 'Prochazka retains the title',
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
  stats: {'SLpM': '3.68'},
  relatedNewsSlugs: [],
);

const _testEntry = RankingEntry(
  rank: 1,
  athleteSlug: 'islam-makhachev',
  name: 'Islam Makhachev',
  note: null,
  record: '27-1-0',
);

void main() {
  // ---------------------------------------------------------------------------
  // StatTile
  // ---------------------------------------------------------------------------
  group('StatTile', () {
    testWidgets('renders label and value text', (tester) async {
      await _pump(tester, const StatTile(label: 'Strikes', value: '3.68'));
      // StatTile uppercases the label.
      expect(find.text('STRIKES'), findsOneWidget);
      expect(find.text('3.68'), findsOneWidget);
    });

    testWidgets('can build without errors when value is empty', (tester) async {
      await _pump(tester, const StatTile(label: 'KO Rate', value: ''));
      expect(find.text('KO RATE'), findsOneWidget);
    });
  });

  // ---------------------------------------------------------------------------
  // UfcSectionHeader
  // ---------------------------------------------------------------------------
  group('UfcSectionHeader', () {
    testWidgets('displays kicker and title both uppercased', (tester) async {
      await _pump(
        tester,
        const UfcSectionHeader(kicker: 'Latest', title: 'News Updates'),
      );
      // Both kicker and title are uppercased by the widget.
      expect(find.text('LATEST'), findsOneWidget);
      expect(find.text('NEWS UPDATES'), findsOneWidget);
    });

    testWidgets('action button is shown when actionLabel is provided',
        (tester) async {
      bool tapped = false;
      await _pump(
        tester,
        UfcSectionHeader(
          kicker: 'Events',
          title: 'Upcoming Fights',
          actionLabel: 'See all',
          onAction: () => tapped = true,
        ),
      );
      // actionLabel is uppercased.
      expect(find.text('SEE ALL'), findsOneWidget);
      await tester.tap(find.text('SEE ALL'));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('action button is absent when actionLabel is null',
        (tester) async {
      await _pump(
        tester,
        const UfcSectionHeader(kicker: 'Rankings', title: 'Pound For Pound'),
      );
      expect(find.byType(TextButton), findsNothing);
    });
  });

  // ---------------------------------------------------------------------------
  // UfcEmptyState
  // ---------------------------------------------------------------------------
  group('UfcEmptyState', () {
    testWidgets('renders title uppercased and message', (tester) async {
      await _pump(
        tester,
        const UfcEmptyState(
          title: 'No Results',
          message: 'Try a different search.',
        ),
      );
      // Title is uppercased by the widget.
      expect(find.text('NO RESULTS'), findsOneWidget);
      expect(find.text('Try a different search.'), findsOneWidget);
    });

    testWidgets('renders sports_mma icon', (tester) async {
      await _pump(
        tester,
        const UfcEmptyState(title: 'Empty', message: 'Nothing here.'),
      );
      expect(find.byIcon(Icons.sports_mma_outlined), findsOneWidget);
    });

    testWidgets('action FilledButton shown and tappable when provided',
        (tester) async {
      bool tapped = false;
      await _pump(
        tester,
        UfcEmptyState(
          title: 'No Favorites',
          message: 'Save your favourite fighters.',
          actionLabel: 'Browse Athletes',
          onAction: () => tapped = true,
        ),
      );
      // The button label is uppercased.
      expect(find.text('BROWSE ATHLETES'), findsOneWidget);
      await tester.tap(find.text('BROWSE ATHLETES'));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('action button absent when actionLabel is null', (tester) async {
      await _pump(
        tester,
        const UfcEmptyState(title: 'Nothing', message: 'No items.'),
      );
      expect(find.byType(FilledButton), findsNothing);
    });
  });

  // ---------------------------------------------------------------------------
  // RankingRow
  // ---------------------------------------------------------------------------
  group('RankingRow', () {
    testWidgets('displays rank number and athlete name', (tester) async {
      await _pump(tester, const RankingRow(entry: _testEntry));
      expect(find.text('1'), findsOneWidget);
      expect(find.text('ISLAM MAKHACHEV'), findsOneWidget);
    });

    testWidgets('trailing arrow shown when onTap is provided', (tester) async {
      await _pump(tester, RankingRow(entry: _testEntry, onTap: () {}));
      expect(find.byIcon(Icons.arrow_forward_ios), findsOneWidget);
    });

    testWidgets('trailing arrow absent when onTap is null', (tester) async {
      await _pump(tester, const RankingRow(entry: _testEntry));
      expect(find.byIcon(Icons.arrow_forward_ios), findsNothing);
    });

    testWidgets('onTap callback is invoked when tapped', (tester) async {
      bool tapped = false;
      await _pump(
        tester,
        RankingRow(entry: _testEntry, onTap: () => tapped = true),
      );
      await tester.tap(find.byType(ListTile));
      await tester.pump();
      expect(tapped, isTrue);
    });
  });

  // ---------------------------------------------------------------------------
  // StoryCard
  // ---------------------------------------------------------------------------
  group('StoryCard', () {
    testWidgets('renders article title', (tester) async {
      await _pump(
        tester,
        SizedBox(
          width: 380,
          height: 500,
          child: StoryCard(article: _testArticle, onTap: () {}),
        ),
      );
      // StoryCard uppercases the title.
      expect(find.text('UFC 327 RECAP'), findsOneWidget);
    });

    testWidgets('onTap callback fires when card is tapped', (tester) async {
      bool tapped = false;
      await _pump(
        tester,
        SizedBox(
          width: 380,
          height: 500,
          child: StoryCard(article: _testArticle, onTap: () => tapped = true),
        ),
      );
      await tester.tap(find.byType(InkWell).first);
      await tester.pump();
      expect(tapped, isTrue);
    });
  });

  // ---------------------------------------------------------------------------
  // EventCard
  // ---------------------------------------------------------------------------
  group('EventCard', () {
    testWidgets('renders event title', (tester) async {
      await _pump(
        tester,
        SizedBox(
          width: 380,
          child: EventCard(event: _testEvent, onTap: () {}),
        ),
      );
      expect(find.text('UFC 327'), findsOneWidget);
    });

    testWidgets('onTap fires when card is tapped', (tester) async {
      bool tapped = false;
      await _pump(
        tester,
        SizedBox(
          width: 380,
          child: EventCard(event: _testEvent, onTap: () => tapped = true),
        ),
      );
      await tester.tap(find.byType(InkWell).first);
      await tester.pump();
      expect(tapped, isTrue);
    });
  });

  // ---------------------------------------------------------------------------
  // AthleteCard
  // ---------------------------------------------------------------------------
  group('AthleteCard', () {
    testWidgets('renders athlete name in uppercase', (tester) async {
      await _pump(
        tester,
        // Use a ListView so the card can take its natural height.
        ListView(
          children: [
            AthleteCard(athlete: _testAthlete, onTap: () {}),
          ],
        ),
      );
      expect(find.text('ISLAM MAKHACHEV'), findsOneWidget);
    });

    testWidgets('shows nickname when provided', (tester) async {
      await _pump(
        tester,
        ListView(
          children: [
            AthleteCard(athlete: _testAthlete, onTap: () {}),
          ],
        ),
      );
      expect(find.textContaining('The Machine'), findsOneWidget);
    });

    testWidgets('onTap callback fires when card is tapped', (tester) async {
      bool tapped = false;
      await _pump(
        tester,
        ListView(
          children: [
            AthleteCard(
              athlete: _testAthlete,
              onTap: () => tapped = true,
            ),
          ],
        ),
      );
      await tester.tap(find.byType(InkWell).first);
      await tester.pump();
      expect(tapped, isTrue);
    });
  });

  // ---------------------------------------------------------------------------
  // UfcPageContainer
  // ---------------------------------------------------------------------------
  group('UfcPageContainer', () {
    testWidgets('renders child widget', (tester) async {
      await _pump(
        tester,
        const UfcPageContainer(child: Text('Hello UFC')),
      );
      expect(find.text('Hello UFC'), findsOneWidget);
    });

    testWidgets('can build with custom padding', (tester) async {
      await _pump(
        tester,
        const UfcPageContainer(
          padding: EdgeInsets.all(32),
          child: Text('Padded'),
        ),
      );
      expect(find.text('Padded'), findsOneWidget);
    });
  });
}
