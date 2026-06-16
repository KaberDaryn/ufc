import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:ufc_app/app/theme/app_theme.dart';
import 'package:ufc_app/data/models/content_models.dart';
import 'package:ufc_app/data/repositories/ufc_repository.dart';
import 'package:ufc_app/animations/ufc_animations.dart';
import 'package:ufc_app/widgets/ufc_widgets.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<HomeFeed> _feedFuture;

  @override
  void initState() {
    super.initState();
    _feedFuture = context.read<UfcRepository>().loadHomeFeed();
  }

  Future<void> _refresh() async {
    setState(() {
      _feedFuture = context.read<UfcRepository>().loadHomeFeed();
    });
    await _feedFuture;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const UfcTopBar(title: 'Home'),
      body: FutureBuilder<HomeFeed>(
        future: _feedFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(UfcSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  UfcShimmer(width: double.infinity, height: 260, borderRadius: 12),
                  const SizedBox(height: UfcSpacing.md),
                  UfcShimmer(width: 200, height: 18, borderRadius: 4),
                  const SizedBox(height: UfcSpacing.lg),
                  ...List.generate(3, (i) => Padding(
                    padding: const EdgeInsets.only(bottom: UfcSpacing.md),
                    child: UfcShimmer(width: double.infinity, height: 120, borderRadius: 12),
                  )),
                ],
              ),
            );
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: UfcPageContainer(
                child: const UfcEmptyState(
                  title: 'Feed unavailable',
                  message:
                      'The home feed could not be loaded from the UFC seed snapshot.',
                ),
              ),
            );
          }
          final feed = snapshot.data!;
          final orderedEvents = [...feed.events]
            ..sort((a, b) {
              final now = DateTime.now().toUtc();
              final aFuture = a.date.isAfter(now);
              final bFuture = b.date.isAfter(now);
              if (aFuture != bFuture) {
                return aFuture ? -1 : 1;
              }
              return a.date.compareTo(b.date);
            });
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                UfcPageContainer(
                  padding: const EdgeInsets.fromLTRB(
                    UfcSpacing.md,
                    UfcSpacing.lg,
                    UfcSpacing.md,
                    UfcSpacing.xl,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'OFFICIAL SNAPSHOT - ${DateFormat('MMM d, y').format(feed.snapshotDate)}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: UfcSpacing.md),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final wide = constraints.maxWidth >= 980;
                          if (wide) {
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: AnimatedReveal(
                                    child: HeroStoryBanner(
                                      article: feed.heroStory,
                                      onTap: () => context.go(
                                        '/news/${feed.heroStory.slug}',
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: UfcSpacing.lg),
                                Expanded(
                                  flex: 2,
                                  child: AnimatedReveal(
                                    delay: const Duration(milliseconds: 80),
                                    child: TopStoriesRail(
                                      stories: feed.topStories,
                                      onTap: (article) =>
                                          context.go('/news/${article.slug}'),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          }
                          return Column(
                            children: [
                              AnimatedReveal(
                                child: HeroStoryBanner(
                                  article: feed.heroStory,
                                  onTap: () => context.go(
                                    '/news/${feed.heroStory.slug}',
                                  ),
                                ),
                              ),
                              const SizedBox(height: UfcSpacing.lg),
                              AnimatedReveal(
                                delay: const Duration(milliseconds: 80),
                                child: TopStoriesRail(
                                  stories: feed.topStories,
                                  onTap: (article) =>
                                      context.go('/news/${article.slug}'),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: UfcSpacing.sm),
                      AnimatedReveal(
                        delay: const Duration(milliseconds: 120),
                        child: Wrap(
                          spacing: UfcSpacing.sm,
                          runSpacing: UfcSpacing.sm,
                          children: [
                            FilledButton.tonal(
                              onPressed: () => context.go('/news'),
                              child: const Text('NEWS'),
                            ),
                            FilledButton.tonal(
                              onPressed: () => context.go('/rankings'),
                              child: const Text('RANKINGS'),
                            ),
                            FilledButton.tonal(
                              onPressed: () => context.go('/watch'),
                              child: const Text('WATCH'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: UfcSpacing.lg),
                      UfcSectionHeader(
                        kicker: 'Upcoming',
                        title: 'Events',
                        actionLabel: 'See all',
                        onAction: () => context.go('/events'),
                      ),
                      const SizedBox(height: UfcSpacing.md),
                      AnimatedReveal(
                        delay: const Duration(milliseconds: 160),
                        child: _HorizontalCardList(
                          children: orderedEvents
                              .map(
                                (event) => EventCard(
                                  event: event,
                                  onTap: () =>
                                      context.go('/events/${event.slug}'),
                                ),
                              )
                              .toList(growable: false),
                        ),
                      ),
                      const SizedBox(height: UfcSpacing.xl),
                      UfcSectionHeader(
                        kicker: 'Featured',
                        title: 'Athletes',
                        actionLabel: 'Explore roster',
                        onAction: () => context.go('/athletes'),
                      ),
                      const SizedBox(height: UfcSpacing.md),
                      AnimatedReveal(
                        delay: const Duration(milliseconds: 220),
                        child: _HorizontalCardList(
                          children: feed.athletes
                              .map(
                                (athlete) => AthleteCard(
                                  athlete: athlete,
                                  onTap: () =>
                                      context.go('/athletes/${athlete.slug}'),
                                ),
                              )
                              .toList(growable: false),
                        ),
                      ),
                      const SizedBox(height: UfcSpacing.xl),
                      UfcSectionHeader(
                        kicker: 'Editorial',
                        title: 'Latest News',
                        actionLabel: 'News',
                        onAction: () => context.go('/news'),
                      ),
                      const SizedBox(height: UfcSpacing.md),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final columns = constraints.maxWidth >= 1050
                              ? 3
                              : constraints.maxWidth >= 720
                              ? 2
                              : 1;
                          if (columns == 1) {
                            return Column(
                              children: feed.latestNews
                                  .map(
                                    (article) => Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: UfcSpacing.md,
                                      ),
                                      child: StoryCard(
                                        article: article,
                                        onTap: () =>
                                            context.go('/news/${article.slug}'),
                                      ),
                                    ),
                                  )
                                  .toList(growable: false),
                            );
                          }
                          return GridView.builder(
                            itemCount: feed.latestNews.length,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: columns,
                                  crossAxisSpacing: UfcSpacing.md,
                                  mainAxisSpacing: UfcSpacing.md,
                                  childAspectRatio: columns == 2 ? 0.92 : 0.88,
                                ),
                            itemBuilder: (context, index) {
                              final article = feed.latestNews[index];
                              return StoryCard(
                                article: article,
                                onTap: () =>
                                    context.go('/news/${article.slug}'),
                              );
                            },
                          );
                        },
                      ),
                      const SizedBox(height: UfcSpacing.xl),
                      UfcSectionHeader(
                        kicker: 'Watch',
                        title: 'Media',
                        actionLabel: 'Open watch',
                        onAction: () => context.go('/watch'),
                      ),
                      const SizedBox(height: UfcSpacing.md),
                      AnimatedReveal(
                        delay: const Duration(milliseconds: 280),
                        child: _HorizontalCardList(
                          children: feed.media
                              .map(
                                (item) => MediaCard(
                                  item: item,
                                  onTap: () => context.go('/watch'),
                                ),
                              )
                              .toList(growable: false),
                        ),
                      ),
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

class _HorizontalCardList extends StatelessWidget {
  const _HorizontalCardList({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 456,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) => children[index],
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemCount: children.length,
      ),
    );
  }
}
