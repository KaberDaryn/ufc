// Adaptive App Shell — Chapter 19 adaptive layout
// ─────────────────────────────────────────────────────────
// Phone   (< 600 px)  → BottomNavigationBar (Material 3)
// Tablet  (600–1199)  → NavigationRail (collapsed icons)
// Desktop (≥ 1200 px) → NavigationRail extended (icons + labels)

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:ufc_app/animations/ufc_animations.dart';
import 'package:ufc_app/app/theme/app_theme.dart';
import 'package:ufc_app/state/preferences_controller.dart';

class UfcBreakpoints {
  /// Phone → tablet
  static const double compact = 600;
  /// Tablet → desktop/web
  static const double expanded = 1200;

  static bool isPhone(double width) => width < compact;
  static bool isTablet(double width) => width >= compact && width < expanded;
  static bool isDesktop(double width) => width >= expanded;
}

class AppShellScreen extends StatefulWidget {
  const AppShellScreen({super.key, required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  @override
  State<AppShellScreen> createState() => _AppShellScreenState();
}

class _AppShellScreenState extends State<AppShellScreen> {
  // The 3 main branches that exist in the router
  static const _railDestinations = [
    _NavItem(icon: Icons.home_outlined,       selectedIcon: Icons.home,        label: 'Home'),
    _NavItem(icon: Icons.event_outlined,       selectedIcon: Icons.event,       label: 'Events'),
    _NavItem(icon: Icons.sports_mma_outlined,  selectedIcon: Icons.sports_mma,  label: 'Athletes'),
  ];

  // Extra shortcuts shown only in the rail (navigate as top-level routes)
  static const _extraDestinations = [
    _NavItem(icon: Icons.newspaper_outlined, selectedIcon: Icons.newspaper, label: 'News',   route: '/news'),
    _NavItem(icon: Icons.search_outlined,    selectedIcon: Icons.search,    label: 'Search', route: '/search'),
    _NavItem(icon: Icons.leaderboard_outlined, selectedIcon: Icons.leaderboard, label: 'Rankings', route: '/rankings'),
    _NavItem(icon: Icons.settings_outlined,  selectedIcon: Icons.settings,  label: 'Settings', route: '/settings'),
  ];

  void _goToBranch(int index) {
    context.read<PreferencesController>().setSelectedTabIndex(index);
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  Widget _animatedBody() => UfcAnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: KeyedSubtree(
          key: ValueKey(widget.navigationShell.currentIndex),
          child: widget.navigationShell,
        ),
      );

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;

        // ── PHONE: bottom nav ────────────────────────────────
        if (UfcBreakpoints.isPhone(w)) {
          return Scaffold(
            body: _animatedBody(),
            bottomNavigationBar: NavigationBar(
              selectedIndex: widget.navigationShell.currentIndex,
              onDestinationSelected: _goToBranch,
              destinations: _railDestinations
                  .map((d) => NavigationDestination(
                        icon: Icon(d.icon),
                        selectedIcon: Icon(d.selectedIcon),
                        label: d.label,
                      ))
                  .toList(),
            ),
          );
        }

        // ── TABLET / DESKTOP: navigation rail ───────────────
        final isDesktop = UfcBreakpoints.isDesktop(w);
        final primary = Theme.of(context).colorScheme.primary;

        return Scaffold(
          body: Row(
            children: [
              // ── Rail ──────────────────────────────────────
              SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: NavigationRail(
                      extended: isDesktop,
                      selectedIndex: widget.navigationShell.currentIndex,
                      onDestinationSelected: _goToBranch,
                      backgroundColor: const Color(0xFF111111),
                      indicatorColor: primary.withValues(alpha: 0.18),
                      minWidth: 72,
                      minExtendedWidth: 200,
                      leading: _RailHeader(extended: isDesktop),
                      trailing: Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: UfcSpacing.lg),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: _extraDestinations.map((d) {
                                return _ExtraRailButton(
                                  item: d,
                                  extended: isDesktop,
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      ),
                      destinations: _railDestinations
                          .map((d) => NavigationRailDestination(
                                icon: Icon(d.icon),
                                selectedIcon: Icon(d.selectedIcon),
                                label: Text(d.label),
                              ))
                          .toList(),
                    ),
                  ),
                ),
              ),
              const VerticalDivider(width: 1, thickness: 1),

              // ── Content ───────────────────────────────────
              Expanded(child: _animatedBody()),
            ],
          ),
        );
      },
    );
  }
}

// ── Data class ──────────────────────────────────────────────
class _NavItem {
  const _NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    this.route,
  });
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final String? route;
}

// ── Rail logo header ────────────────────────────────────────
class _RailHeader extends StatelessWidget {
  const _RailHeader({required this.extended});
  final bool extended;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: UfcSpacing.lg),
      child: extended
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.sports_mma, color: color, size: 22),
                const SizedBox(width: 8),
                Text(
                  'UFC',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                      ),
                ),
              ],
            )
          : Icon(Icons.sports_mma, color: color, size: 26),
    );
  }
}

// ── Extra rail shortcut button ──────────────────────────────
class _ExtraRailButton extends StatelessWidget {
  const _ExtraRailButton({required this.item, required this.extended});
  final _NavItem item;
  final bool extended;

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => context.go(item.route!),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: UfcSpacing.sm,
          vertical: UfcSpacing.xs,
        ),
        child: extended
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(item.icon, size: 22, color: onSurface.withValues(alpha: 0.65)),
                  const SizedBox(width: 12),
                  Text(
                    item.label,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: onSurface.withValues(alpha: 0.65),
                        ),
                  ),
                ],
              )
            : Icon(item.icon, size: 22, color: onSurface.withValues(alpha: 0.65)),
      ),
    );
  }
}
