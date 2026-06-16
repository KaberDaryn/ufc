import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:ufc_app/app/theme/app_theme.dart';
import 'package:ufc_app/data/models/content_models.dart';
import 'package:ufc_app/data/repositories/ufc_repository.dart';
import 'package:ufc_app/data/models/local_saved_models.dart';
import 'package:ufc_app/state/saved_items_controller.dart';
import 'package:ufc_app/state/search_controller.dart';
import 'package:ufc_app/widgets/ufc_widgets.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, required this.initialFilters});

  final SearchFilters initialFilters;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late TextEditingController _queryController;
  String? _lastSearchKey;

  @override
  void initState() {
    super.initState();
    _queryController = TextEditingController(text: widget.initialFilters.query);
    if (_hasExplicitSearch(widget.initialFilters)) {
      _scheduleSearch(widget.initialFilters);
    }
  }

  @override
  void didUpdateWidget(covariant SearchScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialFilters != widget.initialFilters) {
      _queryController.text = widget.initialFilters.query;
      if (_hasExplicitSearch(widget.initialFilters)) {
        _scheduleSearch(widget.initialFilters);
      } else {
        _lastSearchKey = null;
        context.read<AppSearchController>().clear();
      }
    }
  }

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  void _triggerSearch(SearchFilters filters) {
    final repository = context.read<UfcRepository>();
    context.read<AppSearchController>().search(repository, filters);
  }

  void _scheduleSearch(SearchFilters filters) {
    final searchKey = filters.toQueryParameters().toString();
    if (_lastSearchKey == searchKey) {
      return;
    }
    _lastSearchKey = searchKey;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final query = filters.query.trim();
      if (query.isNotEmpty) {
        context.read<SavedItemsController>().addSearchHistory(
          query,
          filters.type.queryValue,
        );
      }
      _triggerSearch(filters);
    });
  }

  bool _hasExplicitSearch(SearchFilters filters) {
    return filters.query.trim().isNotEmpty ||
        filters.type != SearchType.all ||
        (filters.status?.isNotEmpty ?? false) ||
        (filters.division?.isNotEmpty ?? false) ||
        (filters.style?.isNotEmpty ?? false);
  }

  void _pushFilters(SearchFilters filters) {
    final params = filters.toQueryParameters();
    if (!params.containsKey('type')) {
      params['type'] = filters.type.queryValue;
    }
    final uri = Uri(path: '/search', queryParameters: params);
    context.go(uri.toString());
  }

  void _applyRecentSearch(String query, SearchFilters filters) {
    _queryController.text = query;
    _pushFilters(filters.copyWith(query: query));
  }

  void _submitSearch(SearchFilters filters) {
    _pushFilters(filters.copyWith(query: _queryController.text));
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppSearchController>();
    final savedItems = context.read<SavedItemsController>();
    final filters = widget.initialFilters;
    final hasExplicitSearch = _hasExplicitSearch(filters);
    return Scaffold(
      appBar: const UfcTopBar(
        title: 'Search',
        showBack: true,
        backFallbackRoute: '/home',
      ),
      body: UfcPageContainer(
        padding: const EdgeInsets.all(UfcSpacing.lg),
        child: ListView(
          children: [
            Text(
              'SEARCH UFC CONTENT',
              style: Theme.of(context).textTheme.displayMedium,
            ),
            const SizedBox(height: UfcSpacing.md),
            TextField(
              controller: _queryController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _submitSearch(filters),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Search stories, athletes, events, media',
                suffixIcon: IconButton(
                  tooltip: 'Search',
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: () => _submitSearch(filters),
                ),
              ),
            ),
            const SizedBox(height: UfcSpacing.md),
            Wrap(
              spacing: UfcSpacing.sm,
              runSpacing: UfcSpacing.sm,
              children: SearchType.values
                  .map(
                    (type) => ChoiceChip(
                      label: Text(type.label),
                      selected: filters.type == type,
                      onSelected: (_) =>
                          _pushFilters(filters.copyWith(type: type)),
                    ),
                  )
                  .toList(growable: false),
            ),
            const SizedBox(height: UfcSpacing.lg),
            StreamBuilder<List<SearchHistoryEntry>>(
              stream: savedItems.searchHistoryStream,
              initialData: savedItems.searchHistory,
              builder: (context, snapshot) {
                final recentSearches =
                    snapshot.data ?? const <SearchHistoryEntry>[];
                if (filters.query.trim().isNotEmpty ||
                    recentSearches.isEmpty) {
                  return const SizedBox.shrink();
                }
                return _RecentSearchesSection(
                  recentSearches: recentSearches,
                  onApply: (query) => _applyRecentSearch(query, filters),
                );
              },
            ),
            if (!hasExplicitSearch)
              const UfcEmptyState(
                title: 'Search UFC content',
                message:
                    'Enter a fighter, event, story, or media keyword. Recent searches appear here for quick access.',
              )
            else if (controller.isLoading)
              const Center(child: CircularProgressIndicator())
            else if (controller.errorMessage != null)
              UfcEmptyState(
                title: 'Search unavailable',
                message: controller.errorMessage!,
              )
            else if (controller.results == null || controller.results!.isEmpty)
              const UfcEmptyState(
                title: 'No results',
                message:
                    'Try a broader query or switch the content type filter.',
              )
            else
              _SearchResultsView(results: controller.results!),
          ],
        ),
      ),
    );
  }
}

class _SearchResultsView extends StatelessWidget {
  const _SearchResultsView({required this.results});

  final SearchResults results;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (results.news.isNotEmpty) ...[
          const UfcSectionHeader(kicker: 'Results', title: 'News'),
          const SizedBox(height: UfcSpacing.md),
          ...results.news.map(
            (article) => Padding(
              padding: const EdgeInsets.only(bottom: UfcSpacing.md),
              child: StoryCard(
                article: article,
                onTap: () => context.go('/news/${article.slug}'),
              ),
            ),
          ),
          const SizedBox(height: UfcSpacing.lg),
        ],
        if (results.events.isNotEmpty) ...[
          const UfcSectionHeader(kicker: 'Results', title: 'Events'),
          const SizedBox(height: UfcSpacing.md),
          ...results.events.map(
            (event) => Padding(
              padding: const EdgeInsets.only(bottom: UfcSpacing.md),
              child: EventCard(
                event: event,
                onTap: () => context.go('/events/${event.slug}'),
              ),
            ),
          ),
          const SizedBox(height: UfcSpacing.lg),
        ],
        if (results.athletes.isNotEmpty) ...[
          const UfcSectionHeader(kicker: 'Results', title: 'Athletes'),
          const SizedBox(height: UfcSpacing.md),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 900 ? 2 : 1;
              if (columns == 1) {
                return Column(
                  children: results.athletes
                      .map(
                        (athlete) => Padding(
                          padding: const EdgeInsets.only(bottom: UfcSpacing.md),
                          child: AthleteCard(
                            athlete: athlete,
                            onTap: () =>
                                context.go('/athletes/${athlete.slug}'),
                          ),
                        ),
                      )
                      .toList(growable: false),
                );
              }
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: results.athletes.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: UfcSpacing.md,
                  mainAxisSpacing: UfcSpacing.md,
                  childAspectRatio: 0.95,
                ),
                itemBuilder: (context, index) {
                  final athlete = results.athletes[index];
                  return AthleteCard(
                    athlete: athlete,
                    onTap: () => context.go('/athletes/${athlete.slug}'),
                  );
                },
              );
            },
          ),
          const SizedBox(height: UfcSpacing.lg),
        ],
        if (results.media.isNotEmpty) ...[
          const UfcSectionHeader(kicker: 'Results', title: 'Watch'),
          const SizedBox(height: UfcSpacing.md),
          Wrap(
            spacing: UfcSpacing.md,
            runSpacing: UfcSpacing.md,
            children: results.media
                .map(
                  (item) => SizedBox(
                    width: 300,
                    child: MediaCard(
                      item: item,
                      onTap: () => launchUrlString(item.sourceUrl),
                    ),
                  ),
                )
                .toList(growable: false),
          ),
        ],
      ],
    );
  }
}

class _RecentSearchesSection extends StatelessWidget {
  const _RecentSearchesSection({
    required this.recentSearches,
    required this.onApply,
  });

  final List<SearchHistoryEntry> recentSearches;
  final ValueChanged<String> onApply;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final heading = Text(
              'RECENT SEARCHES',
              style: Theme.of(context).textTheme.displaySmall,
            );
            final clearButton = TextButton(
              onPressed: () =>
                  context.read<SavedItemsController>().clearSearchHistory(),
              child: const Text('Clear all'),
            );

            if (constraints.maxWidth < 420) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  heading,
                  Align(
                    alignment: Alignment.centerRight,
                    child: clearButton,
                  ),
                ],
              );
            }

            return Row(
              children: [
                Expanded(child: heading),
                clearButton,
              ],
            );
          },
        ),
        const SizedBox(height: UfcSpacing.sm),
        Wrap(
          spacing: UfcSpacing.sm,
          runSpacing: UfcSpacing.sm,
          children: recentSearches
              .map(
                (entry) => InputChip(
                  label: Text(entry.query),
                  onPressed: () => onApply(entry.query),
                  onDeleted: () => context
                      .read<SavedItemsController>()
                      .removeSearchHistory(entry.id),
                ),
              )
              .toList(growable: false),
        ),
        const SizedBox(height: UfcSpacing.lg),
      ],
    );
  }
}
