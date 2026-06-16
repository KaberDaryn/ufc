import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:ufc_app/app/theme/app_theme.dart';
import 'package:ufc_app/data/models/content_models.dart';
import 'package:ufc_app/data/repositories/ufc_repository.dart';
import 'package:ufc_app/widgets/ufc_widgets.dart';

class RankingsScreen extends StatefulWidget {
  const RankingsScreen({super.key});

  @override
  State<RankingsScreen> createState() => _RankingsScreenState();
}

class _RankingsScreenState extends State<RankingsScreen> {
  String? _selectedSlug;

  Future<
    ({
      RankingsFeed feed,
      Set<String> athleteSlugs,
      Map<String, Athlete> athletesBySlug,
      Map<String, Athlete> athletesByName,
    })
  >
  _loadData(UfcRepository repository) async {
    final rankings = await repository.loadRankings();
    final athletes = await repository.loadAthletes();
    return (
      feed: rankings,
      athleteSlugs: athletes.map((athlete) => athlete.slug).toSet(),
      athletesBySlug: {for (final athlete in athletes) athlete.slug: athlete},
      athletesByName: {for (final athlete in athletes) athlete.name: athlete},
    );
  }

  @override
  Widget build(BuildContext context) {
    final repository = context.read<UfcRepository>();
    return Scaffold(
      appBar: const UfcTopBar(title: 'Rankings'),
      body:
          FutureBuilder<
            ({
              RankingsFeed feed,
              Set<String> athleteSlugs,
              Map<String, Athlete> athletesBySlug,
              Map<String, Athlete> athletesByName,
            })
          >(
            future: _loadData(repository),
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError || !snapshot.hasData) {
                return Center(
                  child: UfcPageContainer(
                    child: const UfcEmptyState(
                      title: 'Rankings unavailable',
                      message: 'The ranking snapshot could not be loaded.',
                    ),
                  ),
                );
              }
              final feed = snapshot.data!.feed;
              final athleteSlugs = snapshot.data!.athleteSlugs;
              final athletesByName = snapshot.data!.athletesByName;
              final divisions = feed.divisions;
              final visibleDivisions = _selectedSlug == null
                  ? divisions
                  : divisions
                        .where((division) => division.slug == _selectedSlug)
                        .toList(growable: false);
              return ListView(
                padding: EdgeInsets.zero,
                children: [
                  UfcPageContainer(
                    padding: const EdgeInsets.all(UfcSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        UfcSectionHeader(
                          kicker: 'Official',
                          title: 'UFC Rankings',
                        ),
                        const SizedBox(height: UfcSpacing.md),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(UfcSpacing.md),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.update_outlined,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                const SizedBox(width: UfcSpacing.sm),
                                Expanded(
                                  child: Text(
                                    'Last updated: ${feed.lastUpdatedLabel} - snapshot ${DateFormat('MMM d, y').format(feed.snapshotDate)}',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: UfcSpacing.md),
                        Wrap(
                          spacing: UfcSpacing.sm,
                          runSpacing: UfcSpacing.sm,
                          children: [
                            ChoiceChip(
                              label: const Text('All divisions'),
                              selected: _selectedSlug == null,
                              onSelected: (_) =>
                                  setState(() => _selectedSlug = null),
                            ),
                            ...divisions.map(
                              (division) => ChoiceChip(
                                label: Text(division.title),
                                selected: _selectedSlug == division.slug,
                                onSelected: (_) => setState(
                                  () => _selectedSlug = division.slug,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: UfcSpacing.lg),
                        ...visibleDivisions.map((division) {
                          final championAthlete =
                              athletesByName[division.champion];
                          return Padding(
                            padding: const EdgeInsets.only(
                              bottom: UfcSpacing.xl,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Card(
                                  clipBehavior: Clip.antiAlias,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (championAthlete != null)
                                        UfcImagePanel(
                                          subtitle: division.title,
                                          imageUrl: championAthlete.imageUrl,
                                          height: 220,
                                          showTitle: false,
                                          alignment: Alignment.topCenter,
                                        ),
                                      Padding(
                                        padding: const EdgeInsets.all(
                                          UfcSpacing.lg,
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              division.gender.toUpperCase(),
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall
                                                  ?.copyWith(
                                                    color: Theme.of(
                                                      context,
                                                    ).colorScheme.primary,
                                                  ),
                                            ),
                                            const SizedBox(
                                              height: UfcSpacing.xs,
                                            ),
                                            Text(
                                              division.title.toUpperCase(),
                                              style: Theme.of(
                                                context,
                                              ).textTheme.displayMedium,
                                            ),
                                            const SizedBox(
                                              height: UfcSpacing.xs,
                                            ),
                                            Text(
                                              'Champion: ${division.champion}',
                                              style: Theme.of(
                                                context,
                                              ).textTheme.titleMedium,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: UfcSpacing.md),
                                ...division.entries.map(
                                  (entry) => RankingRow(
                                    entry: entry,
                                    onTap:
                                        athleteSlugs.contains(entry.athleteSlug)
                                        ? () => context.go(
                                            '/athletes/${entry.athleteSlug}',
                                          )
                                        : null,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
    );
  }
}
