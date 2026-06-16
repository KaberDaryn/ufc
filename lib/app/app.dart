import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ufc_app/app/router/app_router.dart';
import 'package:ufc_app/app/theme/app_theme.dart';
import 'package:ufc_app/data/models/content_models.dart';
import 'package:ufc_app/data/remote/firebase_auth_repository.dart';
import 'package:ufc_app/data/remote/firestore_chat_repository.dart';
import 'package:ufc_app/data/remote/firestore_favorites_repository.dart';
import 'package:ufc_app/data/remote/firestore_predictions_repository.dart';
import 'package:ufc_app/data/repositories/network_ufc_repository.dart';
import 'package:ufc_app/data/repositories/ufc_repository.dart';
import 'package:ufc_app/state/app_session_controller.dart';
import 'package:ufc_app/state/auth_controller.dart';
import 'package:ufc_app/state/chat_controller.dart';
import 'package:ufc_app/state/cloud_favorites_controller.dart';
import 'package:ufc_app/state/network_events_controller.dart';
import 'package:ufc_app/state/network_fighters_controller.dart';
import 'package:ufc_app/state/predictions_controller.dart';
import 'package:ufc_app/state/preferences_controller.dart';
import 'package:ufc_app/state/saved_items_controller.dart';
import 'package:ufc_app/state/search_controller.dart';

class UfcApp extends StatefulWidget {
  const UfcApp({
    super.key,
    required this.sessionController,
    required this.preferencesController,
    required this.savedItemsController,
  });

  final AppSessionController sessionController;
  final PreferencesController preferencesController;
  final SavedItemsController savedItemsController;

  @override
  State<UfcApp> createState() => _UfcAppState();
}

class _UfcAppState extends State<UfcApp> {
  late final AppRouter _appRouter;

  @override
  void initState() {
    super.initState();
    _appRouter = AppRouter(
      widget.sessionController,
      widget.preferencesController,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<NetworkUfcRepository>(
          create: (_) => NetworkUfcRepository(),
          dispose: (_, repository) => repository.dispose(),
        ),
        Provider<UfcRepository>(
          create: (context) => context.read<NetworkUfcRepository>(),
        ),
        Provider<FirebaseAuthRepository>(
          create: (_) => FirebaseAuthRepository(),
        ),
        Provider<FirestoreChatRepository>(
          create: (_) => FirestoreChatRepository(),
        ),
        Provider<FirestoreFavoritesRepository>(
          create: (_) => FirestoreFavoritesRepository(),
        ),
        Provider<FirestorePredictionsRepository>(
          create: (_) => FirestorePredictionsRepository(),
        ),
        ChangeNotifierProvider.value(value: widget.sessionController),
        ChangeNotifierProvider.value(value: widget.preferencesController),
        ChangeNotifierProvider.value(value: widget.savedItemsController),
        ChangeNotifierProvider(create: (_) => AppSearchController()),
        ChangeNotifierProvider(
          create: (context) =>
              AuthController(context.read<FirebaseAuthRepository>()),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              ChatController(context.read<FirestoreChatRepository>()),
        ),
        ChangeNotifierProvider(
          create: (context) => CloudFavoritesController(
            context.read<FirestoreFavoritesRepository>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              NetworkEventsController(context.read<NetworkUfcRepository>()),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              NetworkFightersController(context.read<NetworkUfcRepository>()),
        ),
        ChangeNotifierProvider(
          create: (context) => PredictionsController(
            context.read<FirestorePredictionsRepository>(),
          ),
        ),
      ],
      child: Selector<PreferencesController, _ThemePreferences>(
        selector: (_, preferences) => _ThemePreferences(
          mode: preferences.state.themeMode,
          accent: preferences.state.accent,
        ),
        builder: (context, themePreferences, _) {
          return MaterialApp.router(
            title: 'UFC App',
            debugShowCheckedModeBanner: false,
            themeMode: themePreferences.mode,
            theme: UfcTheme.light(themePreferences.accent),
            darkTheme: UfcTheme.dark(themePreferences.accent),
            routerConfig: _appRouter.router,
          );
        },
      ),
    );
  }
}

class _ThemePreferences {
  const _ThemePreferences({required this.mode, required this.accent});

  final ThemeMode mode;
  final AppAccent accent;

  @override
  bool operator ==(Object other) {
    return other is _ThemePreferences &&
        other.mode == mode &&
        other.accent == accent;
  }

  @override
  int get hashCode => Object.hash(mode, accent);
}
