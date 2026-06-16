import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:ufc_app/animations/ufc_animations.dart';
import 'package:ufc_app/app/theme/app_theme.dart';
import 'package:ufc_app/data/models/content_models.dart';
import 'package:ufc_app/data/models/local_saved_models.dart';
import 'package:ufc_app/data/repositories/ufc_repository.dart';
import 'package:ufc_app/features/not_found/not_found_screen.dart';
import 'package:ufc_app/features/predictions/fight_prediction_card.dart';
import 'package:ufc_app/state/auth_controller.dart';
import 'package:ufc_app/state/cloud_favorites_controller.dart';
import 'package:ufc_app/state/saved_items_controller.dart';
import 'package:ufc_app/widgets/ufc_widgets.dart';

class EventDetailScreen extends StatelessWidget {
  const EventDetailScreen({super.key, required this.eventSlug});

  final String eventSlug;

  Future<_EventDetailBundle?> _load(UfcRepository repository) async {
    final event = await repository.getEventBySlug(eventSlug);
    if (event == null) {
      return null;
    }
    final news = await repository.loadNews();
    final media = await repository.loadMedia();
    return _EventDetailBundle(
      event: event,
      relatedNews: news
          .where((item) => event.relatedNewsSlugs.contains(item.slug))
          .toList(growable: false),
      relatedMedia: media
          .where((item) => event.mediaSlugs.contains(item.slug))
          .toList(growable: false),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repository = context.read<UfcRepository>();
    return Scaffold(
      body: FutureBuilder<_EventDetailBundle?>(
        future: _load(repository),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: UfcLogoLoader());
          }
          final bundle = snapshot.data;
          if (bundle == null) {
            return const NotFoundScreen(
              title: 'Event not found',
              message:
                  'This event slug is not present in the UFC course snapshot.',
            );
          }
          final event = bundle.event;
          final formatter = DateFormat('EEEE, MMMM d - HH:mm');
          final savedController = context.watch<SavedItemsController>();
          final cloudUser = context.watch<AuthController>().user;
          final existingReminder = savedController.reminderForEvent(event.slug);
          final eventFavorite = SavedItem.event(event);
          final isSavedEvent = savedController.isFavorite(eventFavorite.id);
          final isPastEvent = event.date.toLocal().isBefore(DateTime.now());
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                expandedHeight: 320,
                backgroundColor: Colors.white,
                foregroundColor: UfcTheme.black,
                leading: IconButton(
                  onPressed: () =>
                      safeGoBack(context, fallbackRoute: '/events'),
                  icon: const Icon(Icons.arrow_back),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  title: Text(
                    event.title.toUpperCase(),
                    style: Theme.of(context).appBarTheme.titleTextStyle,
                  ),
                  background: UfcImagePanel(
                    subtitle: event.computedStatus,
                    imageUrl: event.imageUrl,
                    height: 320,
                    showTitle: false,
                    alignment: Alignment.center,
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
                        event.subtitle.toUpperCase(),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: UfcSpacing.xs),
                      Text(
                        event.headline.toUpperCase(),
                        style: Theme.of(context).textTheme.displayMedium,
                      ),
                      const SizedBox(height: UfcSpacing.sm),
                      Text(event.summary),
                      const SizedBox(height: UfcSpacing.lg),
                      Wrap(
                        spacing: UfcSpacing.md,
                        runSpacing: UfcSpacing.md,
                        children: [
                          EventCountdownCard(eventDate: event.date, width: 280),
                          StatTile(label: 'Venue', value: event.venue),
                          StatTile(label: 'City', value: event.city),
                          StatTile(
                            label: 'Date',
                            value: DateFormat('MMM d').format(event.date),
                          ),
                          StatTile(
                            label: 'Reminder',
                            value: existingReminder == null ? 'Off' : 'Saved',
                          ),
                        ],
                      ),
                      const SizedBox(height: UfcSpacing.lg),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(UfcSpacing.lg),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'FIGHT NIGHT ACTIONS',
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineMedium,
                              ),
                              const SizedBox(height: UfcSpacing.md),
                              Wrap(
                                spacing: UfcSpacing.sm,
                                runSpacing: UfcSpacing.sm,
                                children: [
                                  FilledButton.icon(
                                    onPressed: () =>
                                        launchUrlString(event.watchUrl),
                                    icon: const Icon(Icons.play_arrow),
                                    label: const Text('WATCH'),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: () =>
                                        launchUrlString(event.ticketUrl),
                                    icon: const Icon(Icons.confirmation_num),
                                    label: const Text('TICKETS'),
                                  ),
                                  FilledButton.tonalIcon(
                                    onPressed: () => context.go(
                                      '/events/${event.slug}/checkout',
                                    ),
                                    icon: const Icon(Icons.lock_outline),
                                    label: const Text('BUY DEMO PASS'),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: isPastEvent
                                        ? null
                                        : () => _openReminderSheet(
                                            context,
                                            event,
                                            existingReminder,
                                          ),
                                    icon: const Icon(
                                      Icons.notifications_active_outlined,
                                    ),
                                    label: Text(
                                      isPastEvent
                                          ? 'REMINDER CLOSED'
                                          : existingReminder == null
                                          ? 'REMIND ME'
                                          : 'EDIT REMINDER',
                                    ),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: () async {
                                      await savedController.toggleFavorite(
                                        eventFavorite,
                                      );
                                      if (context.mounted) {
                                        final cloud = context
                                            .read<CloudFavoritesController>();
                                        if (isSavedEvent) {
                                          await cloud.deleteFavorite(
                                            cloudUser,
                                            eventFavorite.id,
                                          );
                                        } else {
                                          await cloud.saveFavorite(
                                            cloudUser,
                                            eventFavorite,
                                          );
                                        }
                                      }
                                    },
                                    icon: Icon(
                                      isSavedEvent
                                          ? Icons.bookmark
                                          : Icons.bookmark_border,
                                    ),
                                    label: Text(
                                      isSavedEvent
                                          ? 'SAVED EVENT'
                                          : 'SAVE EVENT',
                                    ),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: () => context.go(
                                      '/events/${event.slug}/chat',
                                    ),
                                    icon: const Icon(Icons.forum_outlined),
                                    label: const Text('LIVE CHAT'),
                                  ),
                                  TextButton(
                                    onPressed: () => context.go('/saved'),
                                    child: const Text('OPEN SAVED'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: UfcSpacing.sm),
                              Text(formatter.format(event.date.toLocal())),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: UfcSpacing.xl),
                      UfcSectionHeader(
                        kicker: 'Fight card',
                        title: 'Main bouts',
                      ),
                      const SizedBox(height: UfcSpacing.md),
                      ...event.bouts.asMap().entries.map(
                        (entry) {
                          final i = entry.key;
                          final bout = entry.value;
                          return UfcStaggerItem(
                            index: i,
                            duration: const Duration(milliseconds: 380),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Card(
                                  margin: const EdgeInsets.only(
                                      bottom: UfcSpacing.xs),
                                  child: ListTile(
                                    contentPadding:
                                        const EdgeInsets.all(UfcSpacing.md),
                                    title: Text(
                                      '${bout.redCorner} VS ${bout.blueCorner}',
                                    ),
                                    subtitle: Text(
                                      '${bout.division} - ${bout.isMainCard ? 'Main card' : 'Prelims'}',
                                    ),
                                    trailing: const Icon(Icons.chevron_right),
                                  ),
                                ),
                                FightPredictionCard(
                                  eventSlug: event.slug,
                                  boutIndex: i,
                                  bout: bout,
                                ),
                                const SizedBox(height: UfcSpacing.sm),
                              ],
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: UfcSpacing.xl),
                      if (bundle.relatedNews.isNotEmpty) ...[
                        UfcSectionHeader(
                          kicker: 'Related',
                          title: 'Stories',
                          actionLabel: 'News',
                          onAction: () => context.go('/news'),
                        ),
                        const SizedBox(height: UfcSpacing.md),
                        SizedBox(
                          height: 360,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemBuilder: (context, index) {
                              final article = bundle.relatedNews[index];
                              return SizedBox(
                                width: 320,
                                child: StoryCard(
                                  article: article,
                                  onTap: () =>
                                      context.go('/news/${article.slug}'),
                                ),
                              );
                            },
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: UfcSpacing.md),
                            itemCount: bundle.relatedNews.length,
                          ),
                        ),
                        const SizedBox(height: UfcSpacing.xl),
                      ],
                      if (bundle.relatedMedia.isNotEmpty) ...[
                        UfcSectionHeader(
                          kicker: 'Watch',
                          title: 'Related media',
                          actionLabel: 'Watch',
                          onAction: () => context.go('/watch'),
                        ),
                        const SizedBox(height: UfcSpacing.md),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final columns = constraints.maxWidth >= 900 ? 3 : 1;
                            if (columns == 1) {
                              return Column(
                                children: bundle.relatedMedia
                                    .map(
                                      (item) => Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: UfcSpacing.md,
                                        ),
                                        child: MediaCard(
                                          item: item,
                                          onTap: () => context.go('/watch'),
                                        ),
                                      ),
                                    )
                                    .toList(growable: false),
                              );
                            }
                            return GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: bundle.relatedMedia.length,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: columns,
                                    crossAxisSpacing: UfcSpacing.md,
                                    mainAxisSpacing: UfcSpacing.md,
                                    childAspectRatio: 0.95,
                                  ),
                              itemBuilder: (context, index) {
                                final item = bundle.relatedMedia[index];
                                return MediaCard(
                                  item: item,
                                  onTap: () => context.go('/watch'),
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

  Future<void> _openReminderSheet(
    BuildContext context,
    Event event,
    SavedReminder? existingReminder,
  ) async {
    final controller = context.read<SavedItemsController>();
    final result = await showModalBottomSheet<SavedReminder>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (sheetContext) {
        return ReminderBottomSheet(
          event: event,
          existingReminder: existingReminder,
        );
      },
    );
    if (result != null) {
      if (existingReminder == null) {
        await controller.addReminder(result);
      } else {
        await controller.updateReminder(result);
      }
    }
  }
}

class ReminderBottomSheet extends StatefulWidget {
  const ReminderBottomSheet({
    super.key,
    required this.event,
    this.existingReminder,
  });

  final Event event;
  final SavedReminder? existingReminder;

  @override
  State<ReminderBottomSheet> createState() => _ReminderBottomSheetState();
}

class _ReminderBottomSheetState extends State<ReminderBottomSheet> {
  late String _reminderType;
  late String _watchMode;
  late String _notificationWindow;
  late DateTime _remindAt;

  static const _reminderTypes = [
    'Push alert',
    'Calendar reminder',
    'Watchlist',
  ];
  static const _watchModes = ['PPV', 'Fight Pass', 'Broadcast'];
  static const _windows = [
    '24 hours before',
    '3 hours before',
    '30 minutes before',
  ];

  @override
  void initState() {
    super.initState();
    final existing = widget.existingReminder;
    final now = DateTime.now();
    final eventDate = widget.event.date.toLocal();
    final defaultReminderDate = eventDate
        .subtract(const Duration(hours: 3))
        .clampToReminderRange(now, eventDate);
    _reminderType = existing?.reminderType ?? _reminderTypes.first;
    _watchMode = existing?.watchMode ?? _watchModes.first;
    _notificationWindow = existing?.notificationWindow ?? _windows[1];
    _remindAt =
        existing?.remindAt.clampToReminderRange(now, eventDate) ??
        defaultReminderDate;
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        UfcSpacing.lg,
        UfcSpacing.md,
        UfcSpacing.lg,
        bottomPadding + UfcSpacing.lg,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'FIGHT REMINDER',
              style: Theme.of(context).textTheme.displayMedium,
            ),
            const SizedBox(height: UfcSpacing.sm),
            Text(widget.event.title),
            const SizedBox(height: UfcSpacing.lg),
            Text(
              'Reminder type',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: UfcSpacing.sm),
            Wrap(
              spacing: UfcSpacing.sm,
              children: _reminderTypes
                  .map(
                    (type) => ChoiceChip(
                      label: Text(type),
                      selected: _reminderType == type,
                      onSelected: (_) => setState(() => _reminderType = type),
                    ),
                  )
                  .toList(growable: false),
            ),
            const SizedBox(height: UfcSpacing.md),
            Text('Watch mode', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: UfcSpacing.sm),
            SegmentedButton<String>(
              segments: _watchModes
                  .map(
                    (mode) =>
                        ButtonSegment<String>(value: mode, label: Text(mode)),
                  )
                  .toList(growable: false),
              selected: {_watchMode},
              onSelectionChanged: (value) =>
                  setState(() => _watchMode = value.first),
            ),
            const SizedBox(height: UfcSpacing.md),
            Text(
              'Notification timing',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: UfcSpacing.sm),
            DropdownButtonFormField<String>(
              initialValue: _notificationWindow,
              items: _windows
                  .map(
                    (window) =>
                        DropdownMenuItem(value: window, child: Text(window)),
                  )
                  .toList(growable: false),
              onChanged: (value) => setState(() {
                if (value != null) {
                  _notificationWindow = value;
                }
              }),
            ),
            const SizedBox(height: UfcSpacing.md),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Remind at'),
              subtitle: Text(
                DateFormat('EEE, MMM d - HH:mm').format(_remindAt),
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final now = DateTime.now();
                final eventDate = widget.event.date.toLocal();
                final firstDate = DateTime(now.year, now.month, now.day);
                final lastDate = eventDate.isAfter(now)
                    ? DateTime(eventDate.year, eventDate.month, eventDate.day)
                    : firstDate;
                final initialDate = _remindAt.clampToReminderRange(
                  firstDate,
                  lastDate,
                );
                final pickedDate = await showDatePicker(
                  context: context,
                  initialDate: initialDate,
                  firstDate: firstDate,
                  lastDate: lastDate,
                );
                if (pickedDate == null || !context.mounted) {
                  return;
                }
                final pickedTime = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.fromDateTime(_remindAt),
                );
                if (pickedTime == null || !context.mounted) {
                  return;
                }
                setState(() {
                  _remindAt = DateTime(
                    pickedDate.year,
                    pickedDate.month,
                    pickedDate.day,
                    pickedTime.hour,
                    pickedTime.minute,
                  );
                });
              },
            ),
            const SizedBox(height: UfcSpacing.lg),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  Navigator.pop(
                    context,
                    SavedReminder(
                      id: widget.event.slug,
                      eventSlug: widget.event.slug,
                      eventTitle: widget.event.title,
                      reminderType: _reminderType,
                      watchMode: _watchMode,
                      notificationWindow: _notificationWindow,
                      remindAt: _remindAt,
                      sourceUrl: widget.event.sourceUrl,
                      createdAt: DateTime.now(),
                    ),
                  );
                },
                child: Text(
                  widget.existingReminder == null
                      ? 'SAVE REMINDER'
                      : 'UPDATE REMINDER',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EventDetailBundle {
  const _EventDetailBundle({
    required this.event,
    required this.relatedNews,
    required this.relatedMedia,
  });

  final Event event;
  final List<NewsArticle> relatedNews;
  final List<MediaItem> relatedMedia;
}

extension _ReminderDateClamp on DateTime {
  DateTime clampToReminderRange(DateTime firstDate, DateTime lastDate) {
    if (isBefore(firstDate)) {
      return firstDate;
    }
    if (isAfter(lastDate)) {
      return lastDate;
    }
    return this;
  }
}
