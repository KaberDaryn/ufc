import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:ufc_app/animations/ufc_animations.dart';
import 'package:ufc_app/app/theme/app_theme.dart';
import 'package:ufc_app/data/models/content_models.dart';

void safeGoBack(BuildContext context, {String fallbackRoute = '/home'}) {
  final router = GoRouter.of(context);
  if (router.canPop()) {
    context.pop();
    return;
  }
  context.go(fallbackRoute);
}

class UfcPageContainer extends StatelessWidget {
  const UfcPageContainer({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(UfcSpacing.md),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1220),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class UfcTopBar extends StatelessWidget implements PreferredSizeWidget {
  const UfcTopBar({
    super.key,
    this.title = 'UFC',
    this.showBack = false,
    this.onBack,
    this.backFallbackRoute = '/home',
  });

  final String title;
  final bool showBack;
  final VoidCallback? onBack;
  final String backFallbackRoute;

  @override
  Size get preferredSize => const Size.fromHeight(76);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      titleSpacing: 0,
      leading: showBack
          ? IconButton(
              onPressed:
                  onBack ??
                  () => safeGoBack(context, fallbackRoute: backFallbackRoute),
              icon: const Icon(Icons.arrow_back),
            )
          : IconButton(
              onPressed: () => _openMenu(context),
              icon: const Icon(Icons.menu),
            ),
      title: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            'assets/images/ufc_logo.png',
            height: 24,
            fit: BoxFit.contain,
          ),
          if (title != 'UFC')
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                title.toUpperCase(),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: UfcTheme.black.withValues(alpha: 0.68),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
      actions: [
        IconButton(
          onPressed: () => context.go('/search'),
          icon: const Icon(Icons.search),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(3),
        child: Container(
          height: 3,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  Future<void> _openMenu(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.72,
            ),
            child: ListView(
              shrinkWrap: true,
              children: [
                ListTile(
                  leading: const Icon(Icons.home_outlined),
                  title: const Text('Home'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    context.go('/home');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.event_outlined),
                  title: const Text('Events'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    context.go('/events');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.sports_mma_outlined),
                  title: const Text('Athletes'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    context.go('/athletes');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.feed_outlined),
                  title: const Text('News'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    context.go('/news');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.leaderboard_outlined),
                  title: const Text('Rankings'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    context.go('/rankings');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.ondemand_video_outlined),
                  title: const Text('Watch'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    context.go('/watch');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.notifications_active_outlined),
                  title: const Text('Saved'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    context.go('/saved');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.forum_outlined),
                  title: const Text('Fan Chat'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    context.go('/chat');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: const Text('Cloud Profile'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    context.go('/profile');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.tune),
                  title: const Text('Settings'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    context.go('/settings');
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class UfcSectionHeader extends StatelessWidget {
  const UfcSectionHeader({
    super.key,
    required this.kicker,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String kicker;
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                kicker.toUpperCase(),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: UfcSpacing.xs),
              Text(
                title.toUpperCase(),
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ],
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            child: Text(actionLabel!.toUpperCase()),
          ),
      ],
    );
  }
}

class UfcImagePanel extends StatelessWidget {
  const UfcImagePanel({
    super.key,
    this.title,
    this.subtitle,
    this.imageUrl,
    this.height = 220,
    this.alignment = Alignment.topCenter,
    this.showTitle = true,
    this.titleMaxLines = 2,
    this.titleStyle,
    this.overlayPadding = const EdgeInsets.fromLTRB(18, 18, 18, 18),
  });

  final String? title;
  final String? subtitle;
  final String? imageUrl;
  final double height;
  final Alignment alignment;
  final bool showTitle;
  final int titleMaxLines;
  final TextStyle? titleStyle;
  final EdgeInsets overlayPadding;

  @override
  Widget build(BuildContext context) {
    final hasTitle = showTitle && title != null && title!.trim().isNotEmpty;
    final hasSubtitle = subtitle != null && subtitle!.trim().isNotEmpty;
    final devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
    final cacheHeight = (height * devicePixelRatio).round();
    final cacheWidth = (height * 1.8 * devicePixelRatio).round();
    final foreground = Stack(
      fit: StackFit.expand,
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1C1C1C), Color(0xFF0B0B0B)],
            ),
          ),
        ),
        if (imageUrl != null)
          Image.network(
            imageUrl!,
            fit: BoxFit.cover,
            alignment: alignment,
            filterQuality: FilterQuality.low,
            cacheHeight: cacheHeight,
            cacheWidth: cacheWidth,
            errorBuilder: (_, _, _) => const _UfcImageFallback(),
          ),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.05),
                Colors.black.withValues(alpha: 0.78),
              ],
            ),
          ),
        ),
        if (hasTitle || hasSubtitle)
          Positioned(
            left: overlayPadding.left,
            right: overlayPadding.right,
            bottom: overlayPadding.bottom,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (hasSubtitle)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    color: Theme.of(context).colorScheme.primary,
                    child: Text(
                      subtitle!.toUpperCase(),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                if (hasSubtitle && hasTitle)
                  const SizedBox(height: UfcSpacing.sm),
                if (hasTitle)
                  Text(
                    title!.toUpperCase(),
                    maxLines: titleMaxLines,
                    overflow: TextOverflow.ellipsis,
                    style:
                        titleStyle ??
                        Theme.of(context).textTheme.headlineLarge?.copyWith(
                          color: Colors.white,
                        ),
                  ),
              ],
            ),
          ),
      ],
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(height: height, child: foreground),
    );
  }
}

class _UfcImageFallback extends StatelessWidget {
  const _UfcImageFallback();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF111111),
      child: Center(
        child: Icon(
          Icons.sports_mma_outlined,
          size: 42,
          color: Colors.white.withValues(alpha: 0.52),
        ),
      ),
    );
  }
}

class HeroStoryBanner extends StatelessWidget {
  const HeroStoryBanner({
    super.key,
    required this.article,
    required this.onTap,
  });

  final NewsArticle article;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            UfcImagePanel(
              subtitle: article.category,
              imageUrl: article.imageUrl,
              height: 360,
              showTitle: false,
            ),
            Transform.translate(
              offset: const Offset(24, -24),
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.only(right: 24),
                padding: const EdgeInsets.all(UfcSpacing.lg),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Theme.of(context).dividerColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      article.subtitle,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: UfcSpacing.sm),
                    Text(
                      article.title.toUpperCase(),
                      style: Theme.of(context).textTheme.displayMedium,
                    ),
                    const SizedBox(height: UfcSpacing.sm),
                    Text(article.summary),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AnimatedReveal extends StatelessWidget {
  const AnimatedReveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offset = const Offset(0, 18),
    this.duration = const Duration(milliseconds: 450),
  });

  final Widget child;
  final Duration delay;
  final Offset offset;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration + delay,
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        final delayedValue = delay == Duration.zero
            ? value
            : ((value - (delay.inMilliseconds / duration.inMilliseconds)).clamp(
                0.0,
                1.0,
              )).toDouble();
        return Opacity(
          opacity: delayedValue,
          child: Transform.translate(
            offset: Offset(
              offset.dx * (1 - delayedValue),
              offset.dy * (1 - delayedValue),
            ),
            child: child,
          ),
        );
      },
    );
  }
}

class EventCountdownCard extends StatelessWidget {
  const EventCountdownCard({
    super.key,
    required this.eventDate,
    this.width = 252,
  });

  final DateTime eventDate;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(UfcSpacing.md),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.timer_outlined,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: UfcSpacing.sm),
              Text('COUNTDOWN', style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
          const SizedBox(height: UfcSpacing.sm),
          EventCountdownStrip(eventDate: eventDate, compact: false),
        ],
      ),
    );
  }
}

class EventCountdownStrip extends StatefulWidget {
  const EventCountdownStrip({
    super.key,
    required this.eventDate,
    this.compact = true,
  });

  final DateTime eventDate;
  final bool compact;

  @override
  State<EventCountdownStrip> createState() => _EventCountdownStripState();
}

class _EventCountdownStripState extends State<EventCountdownStrip> {
  Timer? _timer;
  late Duration _remaining;

  @override
  void initState() {
    super.initState();
    _remaining = _readRemaining();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _remaining = _readRemaining();
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Duration _readRemaining() {
    final diff = widget.eventDate.toLocal().difference(DateTime.now());
    return diff.isNegative ? Duration.zero : diff;
  }

  @override
  Widget build(BuildContext context) {
    if (_remaining == Duration.zero) {
      return Container(
        padding: const EdgeInsets.symmetric(
          horizontal: UfcSpacing.sm,
          vertical: UfcSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          'LIVE / STARTED',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    final days = _remaining.inDays;
    final hours = _remaining.inHours.remainder(24);
    final minutes = _remaining.inMinutes.remainder(60);
    final seconds = _remaining.inSeconds.remainder(60);

    final children = [
      _CountdownMetric(label: 'D', value: days, dense: widget.compact),
      _CountdownMetric(label: 'H', value: hours, dense: widget.compact),
      _CountdownMetric(label: 'M', value: minutes, dense: widget.compact),
      _CountdownMetric(label: 'S', value: seconds, dense: widget.compact),
    ];

    return Row(
      mainAxisSize: MainAxisSize.max,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(width: UfcSpacing.xs),
          Expanded(child: children[i]),
        ],
      ],
    );
  }
}

class _CountdownMetric extends StatefulWidget {
  const _CountdownMetric({
    required this.label,
    required this.value,
    this.dense = false,
  });

  final String label;
  final int value;
  final bool dense;

  @override
  State<_CountdownMetric> createState() => _CountdownMetricState();
}

class _CountdownMetricState extends State<_CountdownMetric>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _gateCover;

  bool get _isTopDown {
    switch (widget.label) {
      case 'S':
      case 'H':
        return true;
      case 'M':
      case 'D':
        return false;
      default:
        return true;
    }
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1120),
    );
    _gateCover = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 0,
          end: 1,
        ).chain(CurveTween(curve: Curves.easeInOutQuint)),
        weight: 50,
      ),
      TweenSequenceItem(tween: ConstantTween<double>(1), weight: 20),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1,
          end: 0,
        ).chain(CurveTween(curve: Curves.easeInOutQuint)),
        weight: 30,
      ),
    ]).animate(_controller);
  }

  @override
  void didUpdateWidget(covariant _CountdownMetric oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final idleBackground = UfcTheme.black.withValues(alpha: 0.62);
    final idleBorder = Theme.of(context).dividerColor;
    final overlayAlignment = _isTopDown
        ? Alignment.topCenter
        : Alignment.bottomCenter;
    Widget buildContent({
      required Color valueColor,
      required Color labelColor,
    }) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 1000),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeOut,
            layoutBuilder: (currentChild, previousChildren) {
              return Stack(
                alignment: Alignment.center,
                children: [...previousChildren, ?currentChild],
              );
            },
            transitionBuilder: (child, animation) {
              final curved = CurvedAnimation(
                parent: animation,
                curve: Curves.easeOut,
                reverseCurve: Curves.easeOut,
              );
              final beginOffset = _isTopDown
                  ? const Offset(0, -0.22)
                  : const Offset(0, 0.22);
              return ClipRect(
                child: FadeTransition(
                  opacity: Tween<double>(begin: 0.2, end: 1).animate(curved),
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: beginOffset,
                      end: Offset.zero,
                    ).animate(curved),
                    child: child,
                  ),
                ),
              );
            },
            child: Text(
              widget.value.toString().padLeft(2, '0'),
              key: ValueKey('${widget.label}-${widget.value}'),
              textAlign: TextAlign.center,
              style:
                  (widget.dense
                          ? Theme.of(context).textTheme.titleMedium
                          : Theme.of(context).textTheme.headlineMedium)
                      ?.copyWith(color: valueColor),
            ),
          ),
          Text(
            widget.label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: labelColor,
              fontWeight: FontWeight.w700,
              fontSize: widget.dense ? 11 : null,
            ),
          ),
        ],
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final gateCover = _gateCover.value;
        const tilePadding = EdgeInsets.symmetric(
          horizontal: UfcSpacing.xs,
          vertical: UfcSpacing.xs,
        );
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: idleBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: idleBorder),
                ),
                child: Padding(
                  padding: tilePadding,
                  child: Center(
                    child: buildContent(
                      valueColor: Colors.white,
                      labelColor: Colors.white70,
                    ),
                  ),
                ),
              ),
              if (gateCover > 0.001)
                Positioned.fill(
                  child: IgnorePointer(
                    child: ClipRect(
                      child: Align(
                        alignment: overlayAlignment,
                        heightFactor: gateCover,
                        child: SizedBox.expand(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: accent,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: accent),
                            ),
                            child: Padding(
                              padding: tilePadding,
                              child: Center(
                                child: buildContent(
                                  valueColor: Colors.white,
                                  labelColor: Colors.white70,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class TopStoriesRail extends StatelessWidget {
  const TopStoriesRail({super.key, required this.stories, required this.onTap});

  final List<TopStory> stories;
  final ValueChanged<NewsArticle> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(UfcSpacing.lg),
      decoration: BoxDecoration(
        color: UfcTheme.rail,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'TOP STORIES',
            style: Theme.of(
              context,
            ).textTheme.displayMedium?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: UfcSpacing.md),
          Container(
            height: 2,
            width: 120,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: UfcSpacing.md),
          for (final item in stories) ...[
            InkWell(
              onTap: () => onTap(item.article),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: UfcSpacing.md),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      color: Theme.of(context).colorScheme.primary,
                      alignment: Alignment.center,
                      child: Text(
                        '${item.rank}',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: UfcSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.article.category.toUpperCase(),
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: Colors.white70),
                          ),
                          const SizedBox(height: UfcSpacing.xs),
                          Text(
                            item.article.title.toUpperCase(),
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(color: Color(0x33FFFFFF)),
          ],
        ],
      ),
    );
  }
}

class StoryCard extends StatelessWidget {
  const StoryCard({super.key, required this.article, required this.onTap});

  final NewsArticle article;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final hasBoundedHeight = constraints.maxHeight.isFinite;
        final compactCard = hasBoundedHeight && constraints.maxHeight < 340;
        final imageHeight = compactCard ? 164.0 : 180.0;
        final contentPadding = compactCard ? UfcSpacing.sm : UfcSpacing.md;
        final titleLines = compactCard ? 2 : 3;
        final summaryLines = compactCard ? 2 : 3;
        final content = Padding(
          padding: EdgeInsets.all(contentPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${article.category.toUpperCase()}  •  ${DateFormat('MMM d').format(article.publishedAt).toUpperCase()}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: UfcSpacing.xs),
              Text(
                article.title.toUpperCase(),
                maxLines: titleLines,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: UfcSpacing.xs),
              Text(
                article.summary,
                maxLines: summaryLines,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );

        return RepaintBoundary(
          child: Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: hasBoundedHeight
                    ? MainAxisSize.max
                    : MainAxisSize.min,
                children: [
                  UfcHero(
                    tag: 'news-image-${article.slug}',
                    child: UfcImagePanel(
                      subtitle: article.category,
                      imageUrl: article.imageUrl,
                      height: imageHeight,
                      showTitle: false,
                    ),
                  ),
                  if (hasBoundedHeight) Expanded(child: content) else content,
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class EventCard extends StatelessWidget {
  const EventCard({
    super.key,
    required this.event,
    required this.onTap,
    this.showCountdown = false,
  });

  final Event event;
  final VoidCallback onTap;
  final bool showCountdown;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 300,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                UfcImagePanel(
                  subtitle: event.computedStatus,
                  imageUrl: event.imageUrl,
                  height: 176,
                  showTitle: false,
                  alignment: Alignment.center,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormat(
                          'EEE, MMM d',
                        ).format(event.date).toUpperCase(),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: UfcSpacing.sm),
                      if (showCountdown)
                        EventCountdownStrip(eventDate: event.date)
                      else
                        _MetaPill(label: event.computedStatus),
                      const SizedBox(height: UfcSpacing.sm),
                      Text(
                        event.title.toUpperCase(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: UfcSpacing.xs),
                      Text(
                        event.headline,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: UfcSpacing.xs),
                      Text(
                        '${event.venue} • ${event.city}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AthleteCard extends StatelessWidget {
  const AthleteCard({super.key, required this.athlete, required this.onTap});

  final Athlete athlete;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bounded = constraints.maxHeight.isFinite;
        final compactCard = bounded && constraints.maxHeight < 360;
        final imageHeight = compactCard ? 188.0 : 244.0;
        final content = Padding(
          padding: const EdgeInsets.all(UfcSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                athlete.name.toUpperCase(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: UfcSpacing.xs),
              Text(
                athlete.nickname == null
                    ? athlete.record
                    : '${athlete.nickname} • ${athlete.record}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: UfcSpacing.sm),
              Wrap(
                spacing: UfcSpacing.xs,
                runSpacing: UfcSpacing.xs,
                children: [
                  _MetaPill(label: athlete.status),
                  _MetaPill(label: athlete.style),
                ],
              ),
            ],
          ),
        );

        return RepaintBoundary(
          child: Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: SizedBox(
                width: 260,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: bounded ? MainAxisSize.max : MainAxisSize.min,
                  children: [
                    UfcHero(
                      tag: 'athlete-image-${athlete.slug}',
                      child: UfcImagePanel(
                        subtitle: athlete.division,
                        imageUrl: athlete.imageUrl,
                        height: imageHeight,
                        showTitle: false,
                        alignment: Alignment.topCenter,
                      ),
                    ),
                    if (bounded) Expanded(child: content) else content,
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class MediaCard extends StatelessWidget {
  const MediaCard({super.key, required this.item, required this.onTap});

  final MediaItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 260,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                UfcImagePanel(
                  subtitle: item.label,
                  imageUrl: item.imageUrl,
                  height: 170,
                  showTitle: false,
                ),
                Padding(
                  padding: const EdgeInsets.all(UfcSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title.toUpperCase(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),
                      const SizedBox(height: UfcSpacing.xs),
                      Text('${item.label} - ${item.duration}'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: UfcSpacing.sm,
        vertical: UfcSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Text(
        label.toUpperCase(),
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class RankingRow extends StatelessWidget {
  const RankingRow({super.key, required this.entry, this.onTap});

  final RankingEntry entry;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: UfcSpacing.sm),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primary,
          child: Text(
            '${entry.rank}',
            style: Theme.of(
              context,
            ).textTheme.labelLarge?.copyWith(color: Colors.white),
          ),
        ),
        title: Text(entry.name.toUpperCase()),
        subtitle: Text(_rankingSubtitle(entry)),
        trailing: onTap == null ? null : const Icon(Icons.arrow_forward_ios),
      ),
    );
  }

  String _rankingSubtitle(RankingEntry entry) {
    final parts = <String>[];
    if (entry.record != null && entry.record!.isNotEmpty) {
      parts.add(entry.record!);
    }
    if (entry.note != null && entry.note!.isNotEmpty) {
      parts.add(entry.note!);
    }
    return parts.isEmpty ? 'Official UFC ranking entry' : parts.join(' - ');
  }
}

class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(UfcSpacing.md),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: UfcSpacing.xs),
          Text(
            value.toUpperCase(),
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ],
      ),
    );
  }
}

class SavedReminderTile extends StatelessWidget {
  const SavedReminderTile({
    super.key,
    required this.reminder,
    required this.onOpenEvent,
    required this.onDelete,
  });

  final SavedReminder reminder;
  final VoidCallback onOpenEvent;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat('EEE, MMM d - HH:mm');
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(UfcSpacing.md),
        title: Text(reminder.eventTitle.toUpperCase()),
        subtitle: Text(
          '${reminder.reminderType} - ${reminder.watchMode}\n'
          '${formatter.format(reminder.remindAt.toLocal())} - ${reminder.notificationWindow}',
        ),
        trailing: IconButton(
          onPressed: onDelete,
          icon: const Icon(Icons.delete_outline),
        ),
        onTap: onOpenEvent,
      ),
    );
  }
}

class UfcEmptyState extends StatelessWidget {
  const UfcEmptyState({
    super.key,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(UfcSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.sports_mma_outlined, size: 48),
            const SizedBox(height: UfcSpacing.md),
            Text(
              title.toUpperCase(),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: UfcSpacing.xs),
            Text(message, textAlign: TextAlign.center),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: UfcSpacing.md),
              FilledButton(
                onPressed: onAction,
                child: Text(actionLabel!.toUpperCase()),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
