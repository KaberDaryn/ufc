import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:ufc_app/app/theme/app_theme.dart';
import 'package:ufc_app/data/models/content_models.dart';
import 'package:ufc_app/data/models/local_saved_models.dart';
import 'package:ufc_app/data/repositories/ufc_repository.dart';
import 'package:ufc_app/features/not_found/not_found_screen.dart';
import 'package:ufc_app/state/auth_controller.dart';
import 'package:ufc_app/state/cloud_favorites_controller.dart';
import 'package:ufc_app/state/saved_items_controller.dart';
import 'package:ufc_app/animations/ufc_animations.dart';
import 'package:ufc_app/widgets/ufc_widgets.dart';

class NewsDetailScreen extends StatelessWidget {
  const NewsDetailScreen({super.key, required this.slug});

  final String slug;

  Future<_NewsDetailBundle?> _load(UfcRepository repository) async {
    final article = await repository.getNewsBySlug(slug);
    if (article == null) {
      return null;
    }
    final allNews = await repository.loadNews();
    final related = allNews
        .where((item) => item.slug != article.slug)
        .take(4)
        .toList(growable: false);
    return _NewsDetailBundle(article: article, related: related);
  }

  @override
  Widget build(BuildContext context) {
    final repository = context.read<UfcRepository>();
    return Scaffold(
      appBar: const UfcTopBar(
        title: 'News',
        showBack: true,
        backFallbackRoute: '/news',
      ),
      body: FutureBuilder<_NewsDetailBundle?>(
        future: _load(repository),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: UfcLogoLoader());
          }
          final bundle = snapshot.data;
          if (bundle == null) {
            return const NotFoundScreen(
              title: 'Article not found',
              message:
                  'This news slug is not present in the UFC course snapshot.',
            );
          }
          final article = bundle.article;
          final savedController = context.watch<SavedItemsController>();
          final cloudUser = context.watch<AuthController>().user;
          final articleFavorite = SavedItem.article(article);
          final isSavedArticle = savedController.isFavorite(articleFavorite.id);
          return ListView(
            padding: EdgeInsets.zero,
            children: [
              UfcPageContainer(
                padding: const EdgeInsets.all(UfcSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    UfcHero(
                      tag: 'news-image-${article.slug}',
                      child: UfcImagePanel(
                        subtitle: article.category,
                        imageUrl: article.imageUrl,
                        height: 320,
                        showTitle: false,
                      ),
                    ),
                    const SizedBox(height: UfcSpacing.lg),
                    Text(
                      article.category.toUpperCase(),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: UfcSpacing.xs),
                    Text(
                      article.title.toUpperCase(),
                      style: Theme.of(context).textTheme.displayMedium,
                    ),
                    const SizedBox(height: UfcSpacing.sm),
                    Text(
                      DateFormat(
                        'EEEE, MMMM d, y - HH:mm',
                      ).format(article.publishedAt.toLocal()),
                    ),
                    const SizedBox(height: UfcSpacing.md),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(UfcSpacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              article.subtitle,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: UfcSpacing.md),
                            Text(article.summary),
                            const SizedBox(height: UfcSpacing.md),
                            Text(
                              'This detail page intentionally keeps metadata, summary and source linking instead of mirroring the full UFC article body.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: UfcSpacing.md),
                            Wrap(
                              spacing: UfcSpacing.sm,
                              children: [
                                FilledButton(
                                  onPressed: () =>
                                      launchUrlString(article.sourceUrl),
                                  child: const Text('OPEN ON UFC.COM'),
                                ),
                                OutlinedButton(
                                  onPressed: () => context.go(
                                    '/search?query=${article.category}&type=news',
                                  ),
                                  child: const Text('MORE LIKE THIS'),
                                ),
                                OutlinedButton.icon(
                                  onPressed: () async {
                                    await savedController.toggleFavorite(
                                      articleFavorite,
                                    );
                                    if (context.mounted) {
                                      final cloud = context
                                          .read<CloudFavoritesController>();
                                      if (isSavedArticle) {
                                        await cloud.deleteFavorite(
                                          cloudUser,
                                          articleFavorite.id,
                                        );
                                      } else {
                                        await cloud.saveFavorite(
                                          cloudUser,
                                          articleFavorite,
                                        );
                                      }
                                    }
                                  },
                                  icon: Icon(
                                    isSavedArticle
                                        ? Icons.bookmark
                                        : Icons.bookmark_border,
                                  ),
                                  label: Text(
                                    isSavedArticle
                                        ? 'SAVED ARTICLE'
                                        : 'SAVE ARTICLE',
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: UfcSpacing.xl),
                    UfcSectionHeader(
                      kicker: 'Related',
                      title: 'More stories',
                      actionLabel: 'All news',
                      onAction: () => context.go('/news'),
                    ),
                    const SizedBox(height: UfcSpacing.md),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final columns = constraints.maxWidth >= 900 ? 2 : 1;
                        if (columns == 1) {
                          return Column(
                            children: bundle.related
                                .map(
                                  (related) => Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: UfcSpacing.md,
                                    ),
                                    child: StoryCard(
                                      article: related,
                                      onTap: () =>
                                          context.go('/news/${related.slug}'),
                                    ),
                                  ),
                                )
                                .toList(growable: false),
                          );
                        }
                        return GridView.builder(
                          itemCount: bundle.related.length,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: columns,
                                crossAxisSpacing: UfcSpacing.md,
                                mainAxisSpacing: UfcSpacing.md,
                                childAspectRatio: 0.94,
                              ),
                          itemBuilder: (context, index) {
                            final related = bundle.related[index];
                            return StoryCard(
                              article: related,
                              onTap: () => context.go('/news/${related.slug}'),
                            );
                          },
                        );
                      },
                    ),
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

class _NewsDetailBundle {
  const _NewsDetailBundle({required this.article, required this.related});

  final NewsArticle article;
  final List<NewsArticle> related;
}
