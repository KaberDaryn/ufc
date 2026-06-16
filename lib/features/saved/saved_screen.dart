import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:ufc_app/app/theme/app_theme.dart';
import 'package:ufc_app/data/models/content_models.dart';
import 'package:ufc_app/data/models/local_saved_models.dart';
import 'package:ufc_app/state/saved_items_controller.dart';
import 'package:ufc_app/widgets/ufc_widgets.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.read<SavedItemsController>();
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: const UfcTopBar(
          title: 'Saved',
          showBack: true,
          backFallbackRoute: '/home',
        ),
        body: UfcPageContainer(
          padding: const EdgeInsets.all(UfcSpacing.lg),
          child: Column(
            children: [
              const TabBar(
                isScrollable: true,
                tabs: [
                  Tab(text: 'Reminders'),
                  Tab(text: 'Favorites'),
                  Tab(text: 'Searches'),
                  Tab(text: 'Cache'),
                ],
              ),
              const SizedBox(height: UfcSpacing.md),
              Expanded(
                child: TabBarView(
                  children: [
                    _RemindersTab(controller: controller),
                    _FavoritesTab(controller: controller),
                    _SearchHistoryTab(controller: controller),
                    _OfflineCacheTab(controller: controller),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RemindersTab extends StatelessWidget {
  const _RemindersTab({required this.controller});

  final SavedItemsController controller;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<SavedReminder>>(
      stream: controller.remindersStream,
      initialData: controller.reminders,
      builder: (context, snapshot) {
        final reminders = snapshot.data ?? const <SavedReminder>[];
        if (reminders.isEmpty) {
          return UfcEmptyState(
            title: 'No reminders yet',
            message:
                'Open an event detail page and save a local fight reminder.',
            actionLabel: 'Browse events',
            onAction: () => context.go('/events'),
          );
        }
        return ListView.separated(
          itemBuilder: (context, index) {
            final reminder = reminders[index];
            return SavedReminderTile(
              reminder: reminder,
              onOpenEvent: () => context.go('/events/${reminder.eventSlug}'),
              onDelete: () => controller.removeReminder(reminder.id),
            );
          },
          separatorBuilder: (_, _) => const SizedBox(height: UfcSpacing.sm),
          itemCount: reminders.length,
        );
      },
    );
  }
}

class _FavoritesTab extends StatelessWidget {
  const _FavoritesTab({required this.controller});

  final SavedItemsController controller;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<SavedItem>>(
      stream: controller.favoritesStream,
      initialData: controller.favorites,
      builder: (context, snapshot) {
        final favorites = snapshot.data ?? const <SavedItem>[];
        if (favorites.isEmpty) {
          return const UfcEmptyState(
            title: 'No favorites yet',
            message:
                'Save events, athletes, or articles to keep them in the local database.',
          );
        }
        return ListView.separated(
          itemBuilder: (context, index) {
            final item = favorites[index];
            return Card(
              child: ListTile(
                title: Text(item.title.toUpperCase()),
                subtitle: Text(
                  [
                    item.itemType,
                    if (item.subtitle != null) item.subtitle!,
                  ].join(' - '),
                ),
                trailing: IconButton(
                  onPressed: () => controller.removeFavorite(item.id),
                  icon: const Icon(Icons.delete_outline),
                ),
                onTap: () => _openFavorite(context, item),
              ),
            );
          },
          separatorBuilder: (_, _) => const SizedBox(height: UfcSpacing.sm),
          itemCount: favorites.length,
        );
      },
    );
  }

  void _openFavorite(BuildContext context, SavedItem item) {
    switch (item.itemType) {
      case SavedItemType.event:
        context.go('/events/${item.slug}');
      case SavedItemType.athlete:
        context.go('/athletes/${item.slug}');
      case SavedItemType.news:
        context.go('/news/${item.slug}');
      default:
        context.go('/watch');
    }
  }
}

class _SearchHistoryTab extends StatelessWidget {
  const _SearchHistoryTab({required this.controller});

  final SavedItemsController controller;

  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat('MMM d - HH:mm');
    return StreamBuilder<List<SearchHistoryEntry>>(
      stream: controller.searchHistoryStream,
      initialData: controller.searchHistory,
      builder: (context, snapshot) {
        final searches = snapshot.data ?? const <SearchHistoryEntry>[];
        if (searches.isEmpty) {
          return const UfcEmptyState(
            title: 'No search history',
            message: 'Search queries will be stored locally on this device.',
          );
        }
        return ListView.separated(
          itemBuilder: (context, index) {
            final entry = searches[index];
            return Card(
              child: ListTile(
                title: Text(entry.query),
                subtitle: Text(
                  '${entry.type} - ${formatter.format(entry.createdAt)}',
                ),
                trailing: IconButton(
                  onPressed: () => controller.removeSearchHistory(entry.id),
                  icon: const Icon(Icons.delete_outline),
                ),
                onTap: () => context.go(
                  Uri(
                    path: '/search',
                    queryParameters: {'query': entry.query, 'type': entry.type},
                  ).toString(),
                ),
              ),
            );
          },
          separatorBuilder: (_, _) => const SizedBox(height: UfcSpacing.sm),
          itemCount: searches.length,
        );
      },
    );
  }
}

class _OfflineCacheTab extends StatelessWidget {
  const _OfflineCacheTab({required this.controller});

  final SavedItemsController controller;

  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat('MMM d - HH:mm');
    return StreamBuilder<List<OfflineCachedItem>>(
      stream: controller.offlineCacheStream,
      initialData: controller.offlineCache,
      builder: (context, snapshot) {
        final cache = snapshot.data ?? const <OfflineCachedItem>[];
        if (cache.isEmpty) {
          return const UfcEmptyState(
            title: 'No offline cache yet',
            message:
                'Network responses can be stored here as JSON payloads for offline use.',
          );
        }
        return ListView.separated(
          itemBuilder: (context, index) {
            final item = cache[index];
            return Card(
              child: ListTile(
                title: Text('${item.itemType}: ${item.slug}'),
                subtitle: Text('Cached ${formatter.format(item.cachedAt)}'),
              ),
            );
          },
          separatorBuilder: (_, _) => const SizedBox(height: UfcSpacing.sm),
          itemCount: cache.length,
        );
      },
    );
  }
}
