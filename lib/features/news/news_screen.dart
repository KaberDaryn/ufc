import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:ufc_app/app/theme/app_theme.dart';
import 'package:ufc_app/data/models/content_models.dart';
import 'package:ufc_app/data/repositories/ufc_repository.dart';
import 'package:ufc_app/animations/ufc_animations.dart';
import 'package:ufc_app/widgets/ufc_widgets.dart';

class NewsScreen extends StatelessWidget {
  const NewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = context.read<UfcRepository>();
    return Scaffold(
      appBar: const UfcTopBar(title: 'News'),
      body: FutureBuilder<List<NewsArticle>>(
        future: repository.loadNews(),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: UfcLogoLoader());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: UfcPageContainer(
                child: const UfcEmptyState(
                  title: 'News unavailable',
                  message: 'The UFC news feed could not be loaded.',
                ),
              ),
            );
          }
          final articles = snapshot.data!;
          final featured = articles.first;
          final rest = articles.skip(1).toList(growable: false);
          return ListView(
            padding: EdgeInsets.zero,
            children: [
              UfcPageContainer(
                padding: const EdgeInsets.all(UfcSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HeroStoryBanner(
                      article: featured,
                      onTap: () => context.go('/news/${featured.slug}'),
                    ),
                    const SizedBox(height: UfcSpacing.lg),
                    UfcSectionHeader(
                      kicker: 'Editorial',
                      title: 'Latest stories',
                      actionLabel: 'Search',
                      onAction: () => context.go('/search?type=news'),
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
                            children: rest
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
                          itemCount: rest.length,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: columns,
                                crossAxisSpacing: UfcSpacing.md,
                                mainAxisSpacing: UfcSpacing.md,
                                childAspectRatio: columns == 2 ? 0.92 : 0.9,
                              ),
                          itemBuilder: (context, index) {
                            final article = rest[index];
                            return UfcStaggerItem(
                              index: index % 10,
                              baseDelay: const Duration(milliseconds: 45),
                              child: StoryCard(
                                article: article,
                                onTap: () =>
                                    context.go('/news/${article.slug}'),
                              ),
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
