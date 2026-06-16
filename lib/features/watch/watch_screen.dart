import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:ufc_app/app/theme/app_theme.dart';
import 'package:ufc_app/data/models/content_models.dart';
import 'package:ufc_app/data/repositories/ufc_repository.dart';
import 'package:ufc_app/widgets/ufc_widgets.dart';

class WatchScreen extends StatelessWidget {
  const WatchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = context.read<UfcRepository>();
    return Scaffold(
      appBar: const UfcTopBar(
        title: 'Watch',
        showBack: true,
        backFallbackRoute: '/home',
      ),
      body: FutureBuilder<List<MediaItem>>(
        future: repository.loadMedia(),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: UfcPageContainer(
                child: const UfcEmptyState(
                  title: 'Watch unavailable',
                  message:
                      'The UFC watch and media modules could not be loaded.',
                ),
              ),
            );
          }
          final media = snapshot.data!;
          return ListView(
            padding: EdgeInsets.zero,
            children: [
              UfcPageContainer(
                padding: const EdgeInsets.all(UfcSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const UfcSectionHeader(
                      kicker: 'Streaming',
                      title: 'How to watch',
                    ),
                    const SizedBox(height: UfcSpacing.md),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(UfcSpacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'UFC FIGHT PASS + PPV',
                              style: Theme.of(context).textTheme.displayMedium,
                            ),
                            const SizedBox(height: UfcSpacing.sm),
                            const Text(
                              'This screen adapts UFC.com watch blocks into a Flutter media hub with cards, guides and external CTAs.',
                            ),
                            const SizedBox(height: UfcSpacing.md),
                            Wrap(
                              spacing: UfcSpacing.sm,
                              runSpacing: UfcSpacing.sm,
                              children: [
                                FilledButton(
                                  onPressed: () => launchUrlString(
                                    'https://www.ufc.com/watch',
                                  ),
                                  child: const Text('WATCH LIVE'),
                                ),
                                OutlinedButton(
                                  onPressed: () => launchUrlString(
                                    'https://www.ufcfightpass.com/',
                                  ),
                                  child: const Text('OPEN FIGHT PASS'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: UfcSpacing.xl),
                    const UfcSectionHeader(
                      kicker: 'Media',
                      title: 'Featured watch blocks',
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
                            children: media
                                .map(
                                  (item) => Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: UfcSpacing.md,
                                    ),
                                    child: MediaCard(
                                      item: item,
                                      onTap: () =>
                                          launchUrlString(item.sourceUrl),
                                    ),
                                  ),
                                )
                                .toList(growable: false),
                          );
                        }
                        return GridView.builder(
                          itemCount: media.length,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: columns,
                                crossAxisSpacing: UfcSpacing.md,
                                mainAxisSpacing: UfcSpacing.md,
                                childAspectRatio: columns == 2 ? 0.9 : 0.88,
                              ),
                          itemBuilder: (context, index) {
                            final item = media[index];
                            return MediaCard(
                              item: item,
                              onTap: () => launchUrlString(item.sourceUrl),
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
