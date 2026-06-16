import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:ufc_app/animations/ufc_animations.dart';
import 'package:ufc_app/app/theme/app_theme.dart';
import 'package:ufc_app/data/models/content_models.dart';
import 'package:ufc_app/data/models/local_saved_models.dart';
import 'package:ufc_app/data/repositories/ufc_repository.dart';
import 'package:ufc_app/features/not_found/not_found_screen.dart';
import 'package:ufc_app/state/auth_controller.dart';
import 'package:ufc_app/state/cloud_favorites_controller.dart';
import 'package:ufc_app/state/saved_items_controller.dart';
import 'package:ufc_app/widgets/ufc_widgets.dart';

class AthleteDetailScreen extends StatelessWidget {
  const AthleteDetailScreen({super.key, required this.fighterSlug});

  final String fighterSlug;

  Future<_AthleteDetailBundle?> _load(UfcRepository repository) async {
    final athlete = await repository.getAthleteBySlug(fighterSlug);
    if (athlete == null) {
      return null;
    }
    final news = await repository.loadNews();
    return _AthleteDetailBundle(
      athlete: athlete,
      relatedNews: news
          .where((item) => athlete.relatedNewsSlugs.contains(item.slug))
          .toList(growable: false),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repository = context.read<UfcRepository>();
    return Scaffold(
      body: FutureBuilder<_AthleteDetailBundle?>(
        future: _load(repository),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: UfcLogoLoader());
          }
          final bundle = snapshot.data;
          if (bundle == null) {
            return const NotFoundScreen(
              title: 'Athlete not found',
              message:
                  'This athlete slug is not present in the UFC course snapshot.',
            );
          }
          final athlete = bundle.athlete;
          final savedController = context.watch<SavedItemsController>();
          final cloudUser = context.watch<AuthController>().user;
          final athleteFavorite = SavedItem.athlete(athlete);
          final isSavedAthlete = savedController.isFavorite(athleteFavorite.id);
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                expandedHeight: 300,
                backgroundColor: Colors.white,
                foregroundColor: UfcTheme.black,
                leading: IconButton(
                  onPressed: () =>
                      safeGoBack(context, fallbackRoute: '/athletes'),
                  icon: const Icon(Icons.arrow_back),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  title: Text(
                    athlete.name.toUpperCase(),
                    style: Theme.of(context).appBarTheme.titleTextStyle,
                  ),
                  background: UfcHero(
                    tag: 'athlete-image-${athlete.slug}',
                    child: UfcImagePanel(
                      subtitle: athlete.division,
                      imageUrl: athlete.imageUrl,
                      height: 300,
                      showTitle: false,
                      alignment: Alignment.topCenter,
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: UfcPageContainer(
                  padding: const EdgeInsets.all(UfcSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        athlete.nickname == null
                            ? athlete.division.toUpperCase()
                            : '${athlete.nickname} - ${athlete.division}'
                                  .toUpperCase(),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: UfcSpacing.xs),
                      Text(
                        athlete.name.toUpperCase(),
                        style: Theme.of(context).textTheme.displayMedium,
                      ),
                      const SizedBox(height: UfcSpacing.sm),
                      Text(athlete.bio),
                      const SizedBox(height: UfcSpacing.lg),
                      Wrap(
                        spacing: UfcSpacing.md,
                        runSpacing: UfcSpacing.md,
                        children: athlete.stats.entries
                            .map(
                              (entry) => StatTile(
                                label: entry.key,
                                value: entry.value,
                              ),
                            )
                            .toList(growable: false),
                      ),
                      const SizedBox(height: UfcSpacing.lg),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(UfcSpacing.lg),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'ATHLETE SNAPSHOT',
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineMedium,
                              ),
                              const SizedBox(height: UfcSpacing.md),
                              Text('Record: ${athlete.record}'),
                              const SizedBox(height: UfcSpacing.xs),
                              Text('Stance: ${athlete.stance}'),
                              const SizedBox(height: UfcSpacing.xs),
                              Text('Hometown: ${athlete.hometown}'),
                              const SizedBox(height: UfcSpacing.xs),
                              Text('Last Fight: ${athlete.lastFight}'),
                              const SizedBox(height: UfcSpacing.xs),
                              Text('Next Fight: ${athlete.nextFight}'),
                              const SizedBox(height: UfcSpacing.md),
                              Wrap(
                                spacing: UfcSpacing.sm,
                                children: [
                                  FilledButton(
                                    onPressed: () => context.go(
                                      '/search?query=${athlete.name}&type=news',
                                    ),
                                    child: const Text('RELATED NEWS'),
                                  ),
                                  OutlinedButton(
                                    onPressed: () =>
                                        launchUrlString(athlete.sourceUrl),
                                    child: const Text('OPEN UFC.COM'),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: () async {
                                      await savedController.toggleFavorite(
                                        athleteFavorite,
                                      );
                                      if (context.mounted) {
                                        final cloud = context
                                            .read<CloudFavoritesController>();
                                        if (isSavedAthlete) {
                                          await cloud.deleteFavorite(
                                            cloudUser,
                                            athleteFavorite.id,
                                          );
                                        } else {
                                          await cloud.saveFavorite(
                                            cloudUser,
                                            athleteFavorite,
                                          );
                                        }
                                      }
                                    },
                                    icon: UfcFavBurst(
                                      isFav: isSavedAthlete,
                                      onToggle: () {},
                                      size: 20,
                                    ),
                                    label: Text(
                                      isSavedAthlete
                                          ? 'SAVED ATHLETE'
                                          : 'SAVE ATHLETE',
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (bundle.relatedNews.isNotEmpty) ...[
                        const SizedBox(height: UfcSpacing.xl),
                        UfcSectionHeader(
                          kicker: 'Editorial',
                          title: 'Latest related content',
                          actionLabel: 'All news',
                          onAction: () => context.go('/news'),
                        ),
                        const SizedBox(height: UfcSpacing.md),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final columns = constraints.maxWidth >= 900 ? 2 : 1;
                            if (columns == 1) {
                              return Column(
                                children: bundle.relatedNews
                                    .map(
                                      (article) => Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: UfcSpacing.md,
                                        ),
                                        child: StoryCard(
                                          article: article,
                                          onTap: () => context.go(
                                            '/news/${article.slug}',
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(growable: false),
                              );
                            }
                            return GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: bundle.relatedNews.length,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: columns,
                                    crossAxisSpacing: UfcSpacing.md,
                                    mainAxisSpacing: UfcSpacing.md,
                                    childAspectRatio: 0.94,
                                  ),
                              itemBuilder: (context, index) {
                                final article = bundle.relatedNews[index];
                                return StoryCard(
                                  article: article,
                                  onTap: () =>
                                      context.go('/news/${article.slug}'),
                                );
                              },
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _AthleteDetailBundle {
  const _AthleteDetailBundle({
    required this.athlete,
    required this.relatedNews,
  });

  final Athlete athlete;
  final List<NewsArticle> relatedNews;
}
