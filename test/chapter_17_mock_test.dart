// Chapter 17: Mocking With Mockito
//
// This file demonstrates how to mock external dependencies when unit-testing
// a class that depends on an abstract repository.  It mirrors the approach
// taught in Flutter Apprentice Chapter 17 ("Mocking With Mockito").
//
// In a real project you would annotate with:
//
//   @GenerateNiceMocks([MockSpec<UfcRepository>()])
//   import 'chapter_17_mock_test.mocks.dart';
//
// and regenerate with:
//   dart run build_runner build --delete-conflicting-outputs
//
// Here we use a hand-written Fake (implementing UfcRepository) so the tests
// run without a code-generation step, while demonstrating every concept from
// the chapter: isolation, predictable behaviour, stub responses and
// call-count verification.
//
// Topics covered:
// - Why mocking matters (isolation, speed, fault injection)
// - Creating a Fake/Mock that replaces a real dependency
// - Using when() / thenAnswer() style stubs (via FakeUfcRepository)
// - verify()-style call counting (via callCount / lastFilters inspection)
// - Testing async loading states (isLoading, results, errorMessage)
// - Testing the "skip duplicate search" optimisation in AppSearchController

import 'package:flutter_test/flutter_test.dart';
import 'package:ufc_app/data/models/content_models.dart';
import 'package:ufc_app/data/repositories/ufc_repository.dart';
import 'package:ufc_app/state/search_controller.dart';

// ---------------------------------------------------------------------------
// FakeUfcRepository – manual mock / fake
// ---------------------------------------------------------------------------
//
// In Chapter 17 mockito generates this class automatically from:
//   @GenerateNiceMocks([MockSpec<UfcRepository>()])
//
// The hand-written version below is functionally equivalent for our tests.
// It lets each test stub exactly what search() should return (or throw),
// and records every call so we can verify interactions.

class FakeUfcRepository extends Fake implements UfcRepository {
  // --- stub configuration ---
  SearchResults? _stubbedResult;
  Exception? _stubbedException;

  /// Call this in Arrange to make search() succeed with [result].
  void whenSearchReturn(SearchResults result) {
    _stubbedException = null;
    _stubbedResult = result;
  }

  /// Call this in Arrange to make search() throw [error].
  void whenSearchThrow(Exception error) {
    _stubbedResult = null;
    _stubbedException = error;
  }

  // --- call verification ---
  int searchCallCount = 0;
  SearchFilters? lastFilters;

  @override
  Future<SearchResults> search(SearchFilters filters) async {
    searchCallCount++;
    lastFilters = filters;
    if (_stubbedException != null) throw _stubbedException!;
    return _stubbedResult!;
  }
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

/// Returns an empty SearchResults for the given [filters].
SearchResults emptyResults(SearchFilters filters) => SearchResults(
      filters: filters,
      news: const [],
      events: const [],
      athletes: const [],
      media: const [],
    );

/// Returns a non-empty SearchResults with one news article.
SearchResults newsResults(SearchFilters filters) => SearchResults(
      filters: filters,
      news: [
        NewsArticle(
          slug: 'ufc-327-recap',
          title: 'UFC 327 Recap',
          subtitle: 'Prochazka retains',
          category: 'News',
          publishedAt: DateTime.utc(2026, 4, 12),
          summary: 'Dominant performance.',
          sourceUrl: 'https://www.ufc.com',
        ),
      ],
      events: const [],
      athletes: const [],
      media: const [],
    );

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  group('AppSearchController – mocking UfcRepository', () {
    late FakeUfcRepository fakeRepo;
    late AppSearchController controller;

    // -----------------------------------------------------------------------
    // setUp / tearDown
    // -----------------------------------------------------------------------
    setUp(() {
      // Arrange – create fresh doubles before every test.
      // This mirrors creating a MockRecipeDatabase() in Chapter 17.
      fakeRepo = FakeUfcRepository();
      controller = AppSearchController();
    });

    tearDown(() {
      controller.dispose();
    });

    // -----------------------------------------------------------------------
    // Initial state
    // -----------------------------------------------------------------------
    test('starts with empty filters, no results, and not loading', () {
      // Assert
      expect(controller.filters.query, isEmpty);
      expect(controller.results, isNull);
      expect(controller.isLoading, isFalse);
      expect(controller.errorMessage, isNull);
    });

    // -----------------------------------------------------------------------
    // Successful search
    // -----------------------------------------------------------------------
    test('search() calls repository.search() exactly once', () async {
      // Arrange
      const filters = SearchFilters(query: 'Makhachev');
      fakeRepo.whenSearchReturn(emptyResults(filters));

      // Act
      await controller.search(fakeRepo, filters);

      // Assert – verify the mock was called once (like verify(...).called(1))
      expect(fakeRepo.searchCallCount, 1);
    });

    test('search() passes the correct filters to the repository', () async {
      // Arrange
      const filters = SearchFilters(
        query: 'Jon Jones',
        type: SearchType.athletes,
      );
      fakeRepo.whenSearchReturn(emptyResults(filters));

      // Act
      await controller.search(fakeRepo, filters);

      // Assert
      expect(fakeRepo.lastFilters?.query, 'Jon Jones');
      expect(fakeRepo.lastFilters?.type, SearchType.athletes);
    });

    test('search() stores results after a successful call', () async {
      // Arrange
      const filters = SearchFilters(query: 'UFC 327');
      final stubResults = newsResults(filters);
      fakeRepo.whenSearchReturn(stubResults);

      // Act
      await controller.search(fakeRepo, filters);

      // Assert
      expect(controller.results, isNotNull);
      expect(controller.results!.news.length, 1);
      expect(controller.results!.news.first.title, 'UFC 327 Recap');
      expect(controller.errorMessage, isNull);
    });

    test('search() sets isLoading to false after completion', () async {
      // Arrange
      const filters = SearchFilters(query: 'events');
      fakeRepo.whenSearchReturn(emptyResults(filters));

      // Act
      await controller.search(fakeRepo, filters);

      // Assert
      expect(controller.isLoading, isFalse);
    });

    // -----------------------------------------------------------------------
    // Error / fault injection
    // -----------------------------------------------------------------------
    // Chapter 17: "Fault Injection: Mocking enables you to simulate error
    // conditions or exceptional situations that are hard to create with real
    // dependencies."

    test('search() sets errorMessage when repository throws', () async {
      // Arrange
      const filters = SearchFilters(query: 'bad query');
      fakeRepo.whenSearchThrow(Exception('Network error'));

      // Act
      await controller.search(fakeRepo, filters);

      // Assert
      expect(controller.results, isNull);
      expect(controller.errorMessage, isNotNull);
      expect(controller.errorMessage, contains('Network error'));
      expect(controller.isLoading, isFalse);
    });

    test('search() clears a previous errorMessage on the next successful call',
        () async {
      // Arrange – first call fails
      const filtersA = SearchFilters(query: 'fail');
      fakeRepo.whenSearchThrow(Exception('Timeout'));
      await controller.search(fakeRepo, filtersA);
      expect(controller.errorMessage, isNotNull);

      // Arrange – second call succeeds
      const filtersB = SearchFilters(query: 'success');
      fakeRepo.whenSearchReturn(emptyResults(filtersB));

      // Act
      await controller.search(fakeRepo, filtersB);

      // Assert
      expect(controller.errorMessage, isNull);
      expect(controller.results, isNotNull);
    });

    // -----------------------------------------------------------------------
    // Duplicate-search optimisation
    // -----------------------------------------------------------------------

    test('search() does NOT call the repository a second time for identical filters',
        () async {
      // Arrange
      const filters = SearchFilters(query: 'Makhachev');
      fakeRepo.whenSearchReturn(emptyResults(filters));
      await controller.search(fakeRepo, filters); // first call

      // Act – same filters again
      await controller.search(fakeRepo, filters);

      // Assert – repository was only called once (de-duplication)
      expect(fakeRepo.searchCallCount, 1);
    });

    test('search() DOES call the repository again when filters change',
        () async {
      // Arrange
      const filtersA = SearchFilters(query: 'Jones');
      const filtersB = SearchFilters(query: 'Makhachev');
      fakeRepo.whenSearchReturn(emptyResults(filtersA));
      await controller.search(fakeRepo, filtersA);

      fakeRepo.whenSearchReturn(emptyResults(filtersB));

      // Act – different query
      await controller.search(fakeRepo, filtersB);

      // Assert – repository was called twice
      expect(fakeRepo.searchCallCount, 2);
    });

    // -----------------------------------------------------------------------
    // clear()
    // -----------------------------------------------------------------------

    test('clear() resets all state to initial values', () async {
      // Arrange – perform a search first
      const filters = SearchFilters(query: 'Pereira');
      fakeRepo.whenSearchReturn(newsResults(filters));
      await controller.search(fakeRepo, filters);
      expect(controller.results, isNotNull);

      // Act
      controller.clear();

      // Assert
      expect(controller.results, isNull);
      expect(controller.filters.query, isEmpty);
      expect(controller.isLoading, isFalse);
      expect(controller.errorMessage, isNull);
    });

    test('search() can run again after clear()', () async {
      // Arrange
      const filters = SearchFilters(query: 'Poirier');
      fakeRepo.whenSearchReturn(emptyResults(filters));
      await controller.search(fakeRepo, filters);

      controller.clear();

      fakeRepo.whenSearchReturn(newsResults(filters));

      // Act – search again with the same filters after clear
      await controller.search(fakeRepo, filters);

      // Assert – repository called a second time because clear() reset state
      expect(fakeRepo.searchCallCount, 2);
      expect(controller.results, isNotNull);
    });
  });

  // -------------------------------------------------------------------------
  // SearchResults – isEmpty computed property
  // -------------------------------------------------------------------------
  group('SearchResults – isEmpty', () {
    const filters = SearchFilters();

    test('isEmpty returns true when all lists are empty', () {
      // Arrange & Act
      const result = SearchResults(
        filters: filters,
        news: [],
        events: [],
        athletes: [],
        media: [],
      );
      // Assert
      expect(result.isEmpty, isTrue);
    });

    test('isEmpty returns false when news list has items', () {
      // Arrange
      final result = newsResults(filters);
      // Assert
      expect(result.isEmpty, isFalse);
    });

    test('isEmpty returns false when athletes list has items', () {
      // Arrange
      const result = SearchResults(
        filters: filters,
        news: [],
        events: [],
        athletes: [
          Athlete(
            slug: 'islam-makhachev',
            name: 'Islam Makhachev',
            nickname: 'The Machine',
            division: 'Lightweight',
            status: 'Active',
            style: 'Grappling',
            stance: 'Orthodox',
            hometown: 'Makhachkala, Russia',
            record: '27-1-0',
            bio: 'Champion.',
            sourceUrl: 'https://ufc.com',
            nextFight: 'TBD',
            lastFight: 'UFC 313',
            stats: {},
            relatedNewsSlugs: [],
          ),
        ],
        media: [],
      );
      // Assert
      expect(result.isEmpty, isFalse);
    });
  });
}
