// Animations Showcase Screen
// Demonstrates all Chapter 20-21 animation concepts in one place.
// Accessible from Settings → "Animation Showcase".

import 'package:flutter/material.dart';
import 'package:ufc_app/animations/ufc_animations.dart';
import 'package:ufc_app/app/theme/app_theme.dart';
import 'package:ufc_app/widgets/ufc_widgets.dart';

class AnimationsShowcaseScreen extends StatefulWidget {
  const AnimationsShowcaseScreen({super.key});

  @override
  State<AnimationsShowcaseScreen> createState() =>
      _AnimationsShowcaseScreenState();
}

class _AnimationsShowcaseScreenState extends State<AnimationsShowcaseScreen>
    with SingleTickerProviderStateMixin {
  bool _showStagger = false;
  bool _isFav = false;
  int _counter = 0;
  bool _scaleVisible = false;

  // Rebuild stagger animation
  Key _staggerKey = UniqueKey();

  @override
  void initState() {
    super.initState();
    // Trigger scale after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _scaleVisible = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    return Scaffold(
      appBar: UfcTopBar(
        title: 'Animations',
        showBack: true,
        backFallbackRoute: '/settings',
      ),
      body: ListView(
        padding: const EdgeInsets.all(UfcSpacing.md),
        children: [
          // ─── Section: Lottie Loading ─────────────────────────
          _SectionHeader(title: 'Lottie Loading Animation'),
          const SizedBox(height: UfcSpacing.md),
          const Center(child: UfcLottieLoader(size: 112)),
          const SizedBox(height: UfcSpacing.sm),
          Center(
            child: Text(
              'Included JSON-based Lottie loader\nfor Chapter 20-21 animation requirement',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ),
          const SizedBox(height: UfcSpacing.xl),

          // ─── Section: App Loading ──────────────────────────────
          _SectionHeader(title: 'Red Circle Loading Animation'),
          const SizedBox(height: UfcSpacing.md),
          Center(child: UfcLogoLoader(size: 72)),
          const SizedBox(height: UfcSpacing.sm),
          Center(
            child: Text(
              'Simple UFC red circular loader\nfor app-wide loading states',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ),
          const SizedBox(height: UfcSpacing.xl),

          // ─── Section: Shimmer ──────────────────────────────
          _SectionHeader(title: 'Shimmer Loading Skeleton'),
          const SizedBox(height: UfcSpacing.md),
          UfcShimmer(width: double.infinity, height: 180, borderRadius: 12),
          const SizedBox(height: UfcSpacing.sm),
          Row(
            children: [
              const UfcShimmer(width: 80, height: 80, borderRadius: 8),
              const SizedBox(width: UfcSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    UfcShimmer(
                      width: double.infinity,
                      height: 14,
                      borderRadius: 4,
                    ),
                    const SizedBox(height: 8),
                    const UfcShimmer(width: 120, height: 12, borderRadius: 4),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: UfcSpacing.xl),

          // ─── Section: Scale ────────────────────────────────
          _SectionHeader(title: 'Scale Animation (Elastic In)'),
          const SizedBox(height: UfcSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_scaleVisible)
                UfcScaleIn(
                  key: ValueKey(_scaleVisible),
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.elasticOut,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: primary,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.sports_mma,
                      color: Colors.white,
                      size: 48,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: UfcSpacing.sm),
          Center(
            child: TextButton(
              onPressed: () {
                setState(() {
                  _scaleVisible = false;
                });
                Future.delayed(const Duration(milliseconds: 50), () {
                  if (mounted) setState(() => _scaleVisible = true);
                });
              },
              child: const Text('Replay'),
            ),
          ),
          const SizedBox(height: UfcSpacing.xl),

          // ─── Section: Stagger ──────────────────────────────
          _SectionHeader(title: 'Staggered List Animation'),
          const SizedBox(height: UfcSpacing.md),
          ElevatedButton(
            onPressed: () => setState(() {
              _showStagger = !_showStagger;
              _staggerKey = UniqueKey();
            }),
            child: Text(_showStagger ? 'Hide Items' : 'Show Stagger'),
          ),
          const SizedBox(height: UfcSpacing.sm),
          if (_showStagger)
            Column(
              key: _staggerKey,
              children: List.generate(
                5,
                (i) => UfcStaggerItem(
                  index: i,
                  baseDelay: const Duration(milliseconds: 80),
                  child: Card(
                    margin: const EdgeInsets.only(bottom: UfcSpacing.sm),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: primary.withValues(alpha: 0.15),
                        child: Text(
                          '${i + 1}',
                          style: TextStyle(color: primary),
                        ),
                      ),
                      title: Text('Staggered item ${i + 1}'),
                      subtitle: const Text('Slides + fades in with delay'),
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(height: UfcSpacing.xl),

          // ─── Section: Button Animation ─────────────────────
          _SectionHeader(title: 'Button Press Animation'),
          const SizedBox(height: UfcSpacing.md),
          Center(
            child: UfcAnimatedButton(
              onTap: () => setState(() => _counter++),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  color: primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.touch_app, color: Colors.white),
                    const SizedBox(width: 8),
                    Text(
                      'PRESS ME',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: UfcSpacing.sm),
          Center(
            child: UfcAnimatedCounter(
              count: _counter,
              style: theme.textTheme.headlineLarge,
            ),
          ),
          const SizedBox(height: UfcSpacing.xl),

          // ─── Section: Pulse Ring ───────────────────────────
          _SectionHeader(title: 'Pulse Ring (Live Event Indicator)'),
          const SizedBox(height: UfcSpacing.md),
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                UfcPulseRing(
                  color: primary,
                  size: 12,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: primary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text('LIVE EVENT', style: theme.textTheme.labelLarge),
              ],
            ),
          ),
          const SizedBox(height: UfcSpacing.xl),

          // ─── Section: Favourite Burst ──────────────────────
          _SectionHeader(title: 'Favourite Heart Burst'),
          const SizedBox(height: UfcSpacing.md),
          Center(
            child: Column(
              children: [
                UfcFavBurst(
                  isFav: _isFav,
                  onToggle: () => setState(() => _isFav = !_isFav),
                  size: 48,
                ),
                const SizedBox(height: 8),
                Text(
                  _isFav ? 'Saved! ♥' : 'Tap to save',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: UfcSpacing.xl),

          // ─── Section: Animated Switcher ────────────────────
          _SectionHeader(title: 'Animated Switcher (Cross-Fade + Slide)'),
          const SizedBox(height: UfcSpacing.md),
          UfcAnimatedSwitcher(
            child: _isFav
                ? _DemoCard(
                    key: const ValueKey('on'),
                    color: primary,
                    label: 'SAVED TO FAVOURITES',
                    icon: Icons.favorite,
                  )
                : _DemoCard(
                    key: const ValueKey('off'),
                    color: theme.colorScheme.surface,
                    label: 'NOT YET SAVED',
                    icon: Icons.favorite_border,
                  ),
          ),
          const SizedBox(height: UfcSpacing.xl),

          // ─── Section: Animated Counter ─────────────────────
          _SectionHeader(title: 'Animated Counter (Slot-Machine Roll)'),
          const SizedBox(height: UfcSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton.filled(
                onPressed: () => setState(() {
                  if (_counter > 0) _counter -= 10;
                }),
                icon: const Icon(Icons.remove),
              ),
              const SizedBox(width: 24),
              UfcAnimatedCounter(
                count: _counter,
                style: theme.textTheme.displayMedium,
              ),
              const SizedBox(width: 24),
              IconButton.filled(
                onPressed: () => setState(() => _counter += 10),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          const SizedBox(height: UfcSpacing.xl),

          // ─── Section: Hero Animation Note ─────────────────
          _SectionHeader(title: 'Hero + Page Transition Animations'),
          const SizedBox(height: UfcSpacing.md),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(UfcSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_outline, color: primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'These animations are embedded throughout the app:',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: UfcSpacing.sm),
                  ...[
                    '🦸 Hero animation: athlete images fly from list → detail',
                    '📰 Hero animation: news images fly from list → article',
                    '↔️  Slide transition: all route pushes use fade+slide',
                    '🔄 Tab switcher: fade+slide when switching bottom tabs',
                    '⬆️  Stagger: events list, athletes grid, news grid',
                    '❤️  Fav burst: athlete save button bounces & colors',
                    '🔮 Prediction bars: animated progress as votes come in',
                  ].map(
                    (text) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(text, style: theme.textTheme.bodySmall),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: UfcSpacing.xl),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.1,
          ),
        ),
        const Divider(),
      ],
    );
  }
}

class _DemoCard extends StatelessWidget {
  const _DemoCard({
    super.key,
    required this.color,
    required this.label,
    required this.icon,
  });

  final Color color;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(UfcSpacing.lg),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
