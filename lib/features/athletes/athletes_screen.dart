import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:ufc_app/animations/ufc_animations.dart';
import 'package:ufc_app/app/theme/app_theme.dart';
import 'package:ufc_app/data/models/content_models.dart';
import 'package:ufc_app/state/network_fighters_controller.dart';
import 'package:ufc_app/widgets/ufc_widgets.dart';

class AthletesScreen extends StatefulWidget {
  const AthletesScreen({super.key, required this.initialFilters});

  final SearchFilters initialFilters;

  @override
  State<AthletesScreen> createState() => _AthletesScreenState();
}

class _AthletesScreenState extends State<AthletesScreen> {
  late TextEditingController _searchController;
  late SearchFilters _filters;
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _filters = widget.initialFilters;
    _searchController = TextEditingController(text: _filters.query);
  }

  @override
  void didUpdateWidget(covariant AthletesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialFilters != widget.initialFilters) {
      _filters = widget.initialFilters;
      _searchController.text = _filters.query;
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 250), () {
      if (!mounted) {
        return;
      }
      context.read<NetworkFightersController>().setSearchQuery(value);
    });
  }

  void _pushFilters(SearchFilters filters) {
    final params = filters.toQueryParameters();
    final uri = Uri(
      path: '/athletes',
      queryParameters: params.isEmpty ? null : params,
    );
    context.go(uri.toString());
  }

  Future<void> _openFilterSheet() async {
    final athletes = context.read<NetworkFightersController>().state.fighters;
    final result = await showModalBottomSheet<SearchFilters>(
      context: context,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (context) =>
          AthleteFilterSheet(filters: _filters, athletes: athletes),
    );
    if (result != null) {
      _pushFilters(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<NetworkFightersController>();
    final state = controller.state;

    return Scaffold(
      appBar: const UfcTopBar(title: 'Athletes'),
      body: Builder(
        builder: (context) {
          if (state.isLoading) {
            return const Center(child: UfcLogoLoader());
          }

          if (state.hasError) {
            return Center(
              child: UfcPageContainer(
                child: UfcEmptyState(
                  title: 'Roster unavailable',
                  message: state.errorMessage!,
                  actionLabel: 'Retry',
                  onAction: controller.loadFighters,
                ),
              ),
            );
          }

          final filtered = state.filtered(_filters);
          return RefreshIndicator(
            onRefresh: controller.refreshFighters,
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                UfcPageContainer(
                  padding: const EdgeInsets.all(UfcSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      UfcSectionHeader(
                        kicker: 'Roster',
                        title: 'Athletes',
                        actionLabel: 'Rankings',
                        onAction: () => context.go('/rankings'),
                      ),
                      const SizedBox(height: UfcSpacing.md),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final searchField = TextField(
                            controller: _searchController,
                            textInputAction: TextInputAction.search,
                            decoration: InputDecoration(
                              prefixIcon: const Icon(Icons.search),
                              hintText: 'Search athletes',
                              suffixIcon: IconButton(
                                tooltip: 'Search athletes',
                                icon: const Icon(Icons.arrow_forward),
                                onPressed: () => _pushFilters(
                                  _filters.copyWith(
                                    query: _searchController.text,
                                  ),
                                ),
                              ),
                            ),
                            onChanged: _onSearchChanged,
                            onSubmitted: (value) =>
                                _pushFilters(_filters.copyWith(query: value)),
                          );
                          final filterButton = FilledButton.tonalIcon(
                            onPressed: _openFilterSheet,
                            icon: const Icon(Icons.tune),
                            label: const Text('FILTERS'),
                          );

                          if (constraints.maxWidth < 600) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                searchField,
                                const SizedBox(height: UfcSpacing.sm),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: filterButton,
                                ),
                              ],
                            );
                          }

                          return Row(
                            children: [
                              Expanded(child: searchField),
                              const SizedBox(width: UfcSpacing.sm),
                              filterButton,
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: UfcSpacing.md),
                      Wrap(
                        spacing: UfcSpacing.sm,
                        runSpacing: UfcSpacing.sm,
                        children: [
                          if (_filters.status != null)
                            InputChip(
                              label: Text('Status: ${_filters.status}'),
                              onDeleted: () => _pushFilters(
                                _filters.copyWith(clearStatus: true),
                              ),
                            ),
                          if (_filters.division != null)
                            InputChip(
                              label: Text('Division: ${_filters.division}'),
                              onDeleted: () => _pushFilters(
                                _filters.copyWith(clearDivision: true),
                              ),
                            ),
                          if (_filters.style != null)
                            InputChip(
                              label: Text('Style: ${_filters.style}'),
                              onDeleted: () => _pushFilters(
                                _filters.copyWith(clearStyle: true),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: UfcSpacing.lg),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final columns = constraints.maxWidth >= 1050
                              ? 3
                              : constraints.maxWidth >= 700
                              ? 2
                              : 1;
                          if (columns == 1) {
                            return Column(
                              children: filtered
                                  .map(
                                    (athlete) => Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: UfcSpacing.md,
                                      ),
                                      child: AthleteCard(
                                        athlete: athlete,
                                        onTap: () => context.go(
                                          '/athletes/${athlete.slug}',
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(growable: false),
                            );
                          }
                          return GridView.builder(
                            itemCount: filtered.length,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: columns,
                                  crossAxisSpacing: UfcSpacing.md,
                                  mainAxisSpacing: UfcSpacing.md,
                                  childAspectRatio: columns == 2 ? 0.82 : 0.8,
                                ),
                            itemBuilder: (context, index) {
                              final athlete = filtered[index];
                              return UfcStaggerItem(
                                index: index % 12,
                                baseDelay: const Duration(milliseconds: 40),
                                child: AthleteCard(
                                  athlete: athlete,
                                  onTap: () =>
                                      context.go('/athletes/${athlete.slug}'),
                                ),
                              );
                            },
                          );
                        },
                      ),
                      if (filtered.isEmpty) ...[
                        const SizedBox(height: UfcSpacing.lg),
                        const UfcEmptyState(
                          title: 'No athletes found',
                          message:
                              'Try adjusting the filters or using a broader search query.',
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class AthleteFilterSheet extends StatefulWidget {
  const AthleteFilterSheet({
    super.key,
    required this.filters,
    required this.athletes,
  });

  final SearchFilters filters;
  final List<Athlete> athletes;

  @override
  State<AthleteFilterSheet> createState() => _AthleteFilterSheetState();
}

class _AthleteFilterSheetState extends State<AthleteFilterSheet> {
  late String? _status;
  late String? _division;
  late String? _style;

  @override
  void initState() {
    super.initState();
    _status = widget.filters.status;
    _division = widget.filters.division;
    _style = widget.filters.style;
  }

  @override
  Widget build(BuildContext context) {
    final statuses = _uniqueSorted(widget.athletes.map((item) => item.status));
    final divisions = _uniqueSorted(
      widget.athletes.map((item) => item.division),
    );
    final styles = _uniqueSorted(widget.athletes.map((item) => item.style));

    return Padding(
      padding: const EdgeInsets.all(UfcSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ATHLETE FILTERS',
            style: Theme.of(context).textTheme.displayMedium,
          ),
          const SizedBox(height: UfcSpacing.md),
          DropdownButtonFormField<String?>(
            initialValue: _status,
            decoration: const InputDecoration(labelText: 'Status'),
            items: [
              const DropdownMenuItem<String?>(
                value: null,
                child: Text('Any status'),
              ),
              ...statuses.map(
                (value) =>
                    DropdownMenuItem<String?>(value: value, child: Text(value)),
              ),
            ],
            onChanged: (value) => setState(() => _status = value),
          ),
          const SizedBox(height: UfcSpacing.md),
          DropdownButtonFormField<String?>(
            initialValue: _division,
            decoration: const InputDecoration(labelText: 'Division'),
            items: [
              const DropdownMenuItem<String?>(
                value: null,
                child: Text('Any division'),
              ),
              ...divisions.map(
                (value) =>
                    DropdownMenuItem<String?>(value: value, child: Text(value)),
              ),
            ],
            onChanged: (value) => setState(() => _division = value),
          ),
          const SizedBox(height: UfcSpacing.md),
          DropdownButtonFormField<String?>(
            initialValue: _style,
            decoration: const InputDecoration(labelText: 'Fighting style'),
            items: [
              const DropdownMenuItem<String?>(
                value: null,
                child: Text('Any style'),
              ),
              ...styles.map(
                (value) =>
                    DropdownMenuItem<String?>(value: value, child: Text(value)),
              ),
            ],
            onChanged: (value) => setState(() => _style = value),
          ),
          const SizedBox(height: UfcSpacing.lg),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  widget.filters.copyWith(
                    status: _status,
                    division: _division,
                    style: _style,
                    clearStatus: _status == null,
                    clearDivision: _division == null,
                    clearStyle: _style == null,
                  ),
                );
              },
              child: const Text('APPLY FILTERS'),
            ),
          ),
        ],
      ),
    );
  }
}

List<String> _uniqueSorted(Iterable<String> values) {
  final normalized = values
      .map((value) => value.trim())
      .where((value) => value.isNotEmpty)
      .toSet()
      .toList();
  normalized.sort();
  return normalized;
}
