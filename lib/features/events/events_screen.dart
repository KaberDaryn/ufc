import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:ufc_app/app/theme/app_theme.dart';
import 'package:ufc_app/data/models/content_models.dart';
import 'package:ufc_app/state/network_events_controller.dart';
import 'package:ufc_app/animations/ufc_animations.dart';
import 'package:ufc_app/widgets/ufc_widgets.dart';

class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<NetworkEventsController>();
    final state = controller.state;

    return Scaffold(
      appBar: const UfcTopBar(title: 'Events'),
      body: Builder(
        builder: (context) {
          if (state.isLoading) {
            return const Center(child: UfcLogoLoader());
          }

          if (state.hasError) {
            return Center(
              child: UfcPageContainer(
                child: UfcEmptyState(
                  title: 'Events unavailable',
                  message: state.errorMessage!,
                  actionLabel: 'Retry',
                  onAction: controller.loadEvents,
                ),
              ),
            );
          }

          final events = state.visibleEvents;
          if (events.isEmpty) {
            return Center(
              child: UfcPageContainer(
                child: UfcEmptyState(
                  title: 'No events in this filter',
                  message:
                      'Switch the schedule filter or refresh the event feed.',
                  actionLabel: 'Show all',
                  onAction: () => controller.setFilter(EventScheduleFilter.all),
                ),
              ),
            );
          }

          final featured = events.first;
          return RefreshIndicator(
            onRefresh: controller.refreshEvents,
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                if (state.isRefreshing) const LinearProgressIndicator(),
                UfcPageContainer(
                  padding: const EdgeInsets.all(UfcSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AnimatedReveal(
                        child: _FeaturedEventShowcase(
                          event: featured,
                          onTap: () => context.go('/events/${featured.slug}'),
                        ),
                      ),
                      const SizedBox(height: UfcSpacing.md),
                      AnimatedReveal(
                        delay: const Duration(milliseconds: 80),
                        child: Wrap(
                          spacing: UfcSpacing.md,
                          runSpacing: UfcSpacing.md,
                          children: [
                            _CtaBlock(
                              label: 'WATCH',
                              value: 'PPV + UFC Fight Pass',
                              icon: Icons.play_circle_outline,
                            ),
                            _CtaBlock(
                              label: 'TICKETS',
                              value: featured.venue,
                              icon: Icons.confirmation_num_outlined,
                            ),
                            _CtaBlock(
                              label: 'FOLLOW',
                              value: featured.city,
                              icon: Icons.notifications_outlined,
                            ),
                            EventCountdownCard(eventDate: featured.date),
                          ],
                        ),
                      ),
                      const SizedBox(height: UfcSpacing.xl),
                      UfcSectionHeader(
                        kicker: 'Schedule',
                        title: 'UFC Events',
                        actionLabel: 'Search',
                        onAction: () =>
                            context.go('/search?query=ufc&type=events'),
                      ),
                      const SizedBox(height: UfcSpacing.md),
                      Wrap(
                        spacing: UfcSpacing.sm,
                        runSpacing: UfcSpacing.sm,
                        children: EventScheduleFilter.values
                            .map(
                              (filter) => ChoiceChip(
                                label: Text(filter.label),
                                selected: state.filter == filter,
                                onSelected: (_) => controller.setFilter(filter),
                              ),
                            )
                            .toList(growable: false),
                      ),
                      const SizedBox(height: UfcSpacing.md),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final cols = constraints.maxWidth >= 900 ? 2 : 1;
                          if (cols == 1) {
                            return Column(
                              children: events.asMap().entries.map((entry) {
                                final i = entry.key;
                                final event = entry.value;
                                return UfcStaggerItem(
                                  index: i,
                                  baseDelay: const Duration(milliseconds: 50),
                                  child: Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: UfcSpacing.md,
                                    ),
                                    child: UfcAnimatedButton(
                                      onTap: () =>
                                          context.go('/events/${event.slug}'),
                                      child: EventCard(
                                        event: event,
                                        onTap: () =>
                                            context.go('/events/${event.slug}'),
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            );
                          }
                          return GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: UfcSpacing.md,
                                  mainAxisSpacing: UfcSpacing.md,
                                  childAspectRatio: 1.55,
                                ),
                            itemCount: events.length,
                            itemBuilder: (context, i) {
                              final event = events[i];
                              return UfcStaggerItem(
                                index: i % 8,
                                baseDelay: const Duration(milliseconds: 40),
                                child: UfcAnimatedButton(
                                  onTap: () =>
                                      context.go('/events/${event.slug}'),
                                  child: EventCard(
                                    event: event,
                                    onTap: () =>
                                        context.go('/events/${event.slug}'),
                                  ),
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
            ),
          );
        },
      ),
    );
  }
}

class _CtaBlock extends StatelessWidget {
  const _CtaBlock({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      padding: const EdgeInsets.all(UfcSpacing.md),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: UfcSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: UfcSpacing.xs),
                Text(value, style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturedEventShowcase extends StatelessWidget {
  const _FeaturedEventShowcase({required this.event, required this.onTap});

  final Event event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            UfcImagePanel(
              subtitle: event.computedStatus,
              imageUrl: event.imageUrl,
              height: 320,
              showTitle: false,
              alignment: Alignment.center,
            ),
            Padding(
              padding: const EdgeInsets.all(UfcSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${DateFormat('EEE, MMM d').format(event.date).toUpperCase()} - ${event.city.toUpperCase()}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: UfcSpacing.sm),
                  SizedBox(
                    width: 264,
                    child: EventCountdownStrip(
                      eventDate: event.date,
                      compact: false,
                    ),
                  ),
                  const SizedBox(height: UfcSpacing.sm),
                  Text(
                    event.title.toUpperCase(),
                    style: Theme.of(context).textTheme.displayMedium,
                  ),
                  const SizedBox(height: UfcSpacing.sm),
                  Text(
                    event.headline,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: UfcSpacing.md),
                  Text(event.summary),
                  const SizedBox(height: UfcSpacing.md),
                  Wrap(
                    spacing: UfcSpacing.sm,
                    runSpacing: UfcSpacing.sm,
                    children: [
                      _EventInfoChip(label: 'Venue', value: event.venue),
                      _EventInfoChip(label: 'City', value: event.city),
                      _EventInfoChip(label: 'Headline', value: event.subtitle),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EventInfoChip extends StatelessWidget {
  const _EventInfoChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: UfcSpacing.sm,
        vertical: UfcSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Text(
        '$label: $value',
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}
