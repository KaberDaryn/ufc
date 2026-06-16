import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:ufc_app/app/theme/app_theme.dart';
import 'package:ufc_app/data/models/content_models.dart';
import 'package:ufc_app/state/app_session_controller.dart';
import 'package:ufc_app/state/preferences_controller.dart';
import 'package:ufc_app/widgets/ufc_widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final preferences = context.watch<PreferencesController>();
    final session = context.watch<AppSessionController>();
    final state = preferences.state;
    return Scaffold(
      appBar: const UfcTopBar(
        title: 'Settings',
        showBack: true,
        backFallbackRoute: '/home',
      ),
      body: UfcPageContainer(
        padding: const EdgeInsets.all(UfcSpacing.lg),
        child: ListView(
          children: [
            const UfcSectionHeader(
              kicker: 'Preferences',
              title: 'Theme & saved setup',
            ),
            const SizedBox(height: UfcSpacing.md),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(UfcSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'THEME MODE',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: UfcSpacing.sm),
                    SegmentedButton<ThemeMode>(
                      segments: const [
                        ButtonSegment(
                          value: ThemeMode.dark,
                          label: Text('Dark'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.light,
                          label: Text('Light'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.system,
                          label: Text('System'),
                        ),
                      ],
                      selected: {state.themeMode},
                      onSelectionChanged: (value) =>
                          preferences.setThemeMode(value.first),
                    ),
                    const SizedBox(height: UfcSpacing.lg),
                    Text(
                      'ACCENT',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: UfcSpacing.sm),
                    Wrap(
                      spacing: UfcSpacing.sm,
                      runSpacing: UfcSpacing.sm,
                      children: AppAccent.values
                          .map(
                            (accent) => ChoiceChip(
                              label: Text(accent.label),
                              selected: state.accent == accent,
                              onSelected: (_) => preferences.setAccent(accent),
                            ),
                          )
                          .toList(growable: false),
                    ),
                    const SizedBox(height: UfcSpacing.lg),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: state.compactCards,
                      onChanged: preferences.setCompactCards,
                      title: const Text('Compact cards'),
                      subtitle: const Text(
                        'Tighter spacing for list and grid cards',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: UfcSpacing.lg),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(UfcSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'FAN PROFILE',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: UfcSpacing.sm),
                    Text(
                      session.setup == null
                          ? 'Profile not configured.'
                          : '${session.setup!.fanName} - ${session.setup!.favoriteDivision} - ${session.setup!.favoriteFighterSlug}',
                    ),
                    const SizedBox(height: UfcSpacing.md),
                    OutlinedButton(
                      onPressed: session.setup == null
                          ? null
                          : () => session.clearSetup(),
                      child: const Text('CLEAR PROFILE'),
                    ),
                    const SizedBox(height: UfcSpacing.xl),
                    const Divider(),
                    const SizedBox(height: UfcSpacing.md),
                    Text(
                      'DEVELOPER',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: UfcSpacing.sm),
                    Text(
                      'Explore animation features from Chapters 20-21.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: UfcSpacing.md),
                    OutlinedButton.icon(
                      onPressed: () => context.go('/animations'),
                      icon: const Icon(Icons.animation),
                      label: const Text('ANIMATION SHOWCASE'),
                    ),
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
