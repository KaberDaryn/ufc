import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:ufc_app/app/theme/app_theme.dart';
import 'package:ufc_app/data/models/local_saved_models.dart';
import 'package:ufc_app/state/auth_controller.dart';
import 'package:ufc_app/state/cloud_favorites_controller.dart';
import 'package:ufc_app/widgets/ufc_widgets.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final cloudFavorites = context.watch<CloudFavoritesController>();
    final user = auth.user;
    return Scaffold(
      appBar: const UfcTopBar(
        title: 'Profile',
        showBack: true,
        backFallbackRoute: '/home',
      ),
      body: UfcPageContainer(
        padding: const EdgeInsets.all(UfcSpacing.lg),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(UfcSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user == null ? 'CLOUD PROFILE' : user.displayName,
                  style: Theme.of(context).textTheme.displayMedium,
                ),
                const SizedBox(height: UfcSpacing.md),
                if (user == null)
                  const Text(
                    'Sign in with Firebase Auth to use cloud chat and cloud favorites.',
                  )
                else ...[
                  Text('Email: ${user.email}'),
                  const SizedBox(height: UfcSpacing.sm),
                  Text('UID: ${user.uid}'),
                  const SizedBox(height: UfcSpacing.lg),
                  Text(
                    'CLOUD FAVORITES',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: UfcSpacing.sm),
                  StreamBuilder<List<SavedItem>>(
                    stream: cloudFavorites.watchFavorites(user),
                    builder: (context, snapshot) {
                      final favorites = snapshot.data ?? const <SavedItem>[];
                      if (favorites.isEmpty) {
                        return const Text(
                          'No cloud favorites yet. Save an event, athlete, or article while signed in.',
                        );
                      }
                      return Column(
                        children: favorites
                            .take(5)
                            .map(
                              (item) => ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(item.title),
                                subtitle: Text(item.itemType),
                              ),
                            )
                            .toList(growable: false),
                      );
                    },
                  ),
                ],
                const SizedBox(height: UfcSpacing.lg),
                Wrap(
                  spacing: UfcSpacing.sm,
                  runSpacing: UfcSpacing.sm,
                  children: [
                    FilledButton(
                      onPressed: () => context.go('/auth'),
                      child: Text(user == null ? 'SIGN IN' : 'AUTH SETTINGS'),
                    ),
                    OutlinedButton(
                      onPressed: () => context.go('/chat'),
                      child: const Text('OPEN FAN CHAT'),
                    ),
                    if (user != null)
                      TextButton(
                        onPressed: auth.signOut,
                        child: const Text('SIGN OUT'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
