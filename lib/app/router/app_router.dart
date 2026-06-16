import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ufc_app/data/models/content_models.dart';
import 'package:ufc_app/features/auth/auth_screen.dart';
import 'package:ufc_app/features/athletes/athlete_detail_screen.dart';
import 'package:ufc_app/features/athletes/athletes_screen.dart';
import 'package:ufc_app/features/animations/animations_showcase_screen.dart';
import 'package:ufc_app/features/chat/chat_screen.dart';
import 'package:ufc_app/features/checkout/checkout_screen.dart';
import 'package:ufc_app/features/events/event_detail_screen.dart';
import 'package:ufc_app/features/events/events_screen.dart';
import 'package:ufc_app/features/home/home_screen.dart';
import 'package:ufc_app/features/login/login_screen.dart';
import 'package:ufc_app/features/news/news_detail_screen.dart';
import 'package:ufc_app/features/news/news_screen.dart';
import 'package:ufc_app/features/not_found/not_found_screen.dart';
import 'package:ufc_app/features/profile/profile_screen.dart';
import 'package:ufc_app/features/rankings/rankings_screen.dart';
import 'package:ufc_app/features/saved/saved_screen.dart';
import 'package:ufc_app/features/search/search_screen.dart';
import 'package:ufc_app/features/settings/settings_screen.dart';
import 'package:ufc_app/features/shell/app_shell_screen.dart';
import 'package:ufc_app/features/watch/watch_screen.dart';
import 'package:ufc_app/state/app_session_controller.dart';
import 'package:ufc_app/state/preferences_controller.dart';

class AppRouter {
  AppRouter(this.session, this.preferences);

  final AppSessionController session;
  final PreferencesController preferences;

  final _rootNavigatorKey = GlobalKey<NavigatorState>();
  final _homeNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'home');
  final _eventsNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'events');
  final _athletesNavigatorKey = GlobalKey<NavigatorState>(
    debugLabel: 'athletes',
  );

  String get _selectedTabRoute => switch (preferences.state.selectedTabIndex) {
    1 => '/events',
    2 => '/athletes',
    _ => '/home',
  };

  Page<void> _buildFadeSlidePage({
    required GoRouterState state,
    required Widget child,
    Offset beginOffset = const Offset(0.035, 0.02),
  }) {
    return CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 260),
      reverseTransitionDuration: const Duration(milliseconds: 220),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: beginOffset,
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  Page<void> _buildStaticPage({
    required GoRouterState state,
    required Widget child,
  }) {
    return NoTransitionPage<void>(key: state.pageKey, child: child);
  }

  late final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    refreshListenable: session,
    redirect: (context, state) {
      final location = state.uri.path;
      final isLogin = location == '/login';
      final needsSetup = !session.hasSetup;

      if (location == '/trending/all') {
        return '/news';
      }
      if (location == '/athletes/all') {
        return '/athletes';
      }
      if (location == '/athletes/all/active') {
        return '/athletes?status=Active';
      }
      if (location == '/search' && state.uri.queryParameters.containsKey('q')) {
        final queryParameters = Map<String, String>.from(
          state.uri.queryParameters,
        );
        final query = queryParameters.remove('q');
        if (query != null) {
          queryParameters['query'] = query;
        }
        queryParameters.putIfAbsent('type', () => 'all');
        return Uri(
          path: '/search',
          queryParameters: queryParameters,
        ).toString();
      }
      if (location == '/') {
        return needsSetup ? '/login' : _selectedTabRoute;
      }
      if (location == '/saved' && needsSetup) {
        return Uri(
          path: '/login',
          queryParameters: {'from': state.uri.toString()},
        ).toString();
      }
      if (isLogin && !needsSetup) {
        final from = state.uri.queryParameters['from'];
        return from?.isNotEmpty == true ? from : _selectedTabRoute;
      }
      return null;
    },
    errorBuilder: (context, state) =>
        NotFoundScreen(title: 'Routing error', message: state.error.toString()),
    routes: [
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) => _buildFadeSlidePage(
          state: state,
          beginOffset: const Offset(0, 0.04),
          child: LoginScreen(from: state.uri.queryParameters['from']),
        ),
      ),
      GoRoute(
        path: '/auth',
        pageBuilder: (context, state) =>
            _buildFadeSlidePage(state: state, child: const AuthScreen()),
      ),
      GoRoute(
        path: '/profile',
        pageBuilder: (context, state) =>
            _buildFadeSlidePage(state: state, child: const ProfileScreen()),
      ),
      GoRoute(
        path: '/chat',
        pageBuilder: (context, state) =>
            _buildFadeSlidePage(state: state, child: const ChatScreen()),
      ),
      GoRoute(
        path: '/watch',
        pageBuilder: (context, state) =>
            _buildFadeSlidePage(state: state, child: const WatchScreen()),
      ),
      GoRoute(
        path: '/news',
        pageBuilder: (context, state) =>
            _buildFadeSlidePage(state: state, child: const NewsScreen()),
        routes: [
          GoRoute(
            path: ':slug',
            pageBuilder: (context, state) => _buildFadeSlidePage(
              state: state,
              beginOffset: const Offset(0.05, 0),
              child: NewsDetailScreen(slug: state.pathParameters['slug']!),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/rankings',
        pageBuilder: (context, state) =>
            _buildFadeSlidePage(state: state, child: const RankingsScreen()),
      ),
      GoRoute(
        path: '/search',
        pageBuilder: (context, state) => _buildFadeSlidePage(
          state: state,
          child: SearchScreen(
            initialFilters: SearchFilters.fromQueryParameters(
              state.uri.queryParameters,
            ),
          ),
        ),
      ),
      GoRoute(
        path: '/saved',
        pageBuilder: (context, state) =>
            _buildFadeSlidePage(state: state, child: const SavedScreen()),
      ),
      GoRoute(
        path: '/settings',
        pageBuilder: (context, state) =>
            _buildFadeSlidePage(state: state, child: const SettingsScreen()),
      ),
      GoRoute(
        path: '/animations',
        pageBuilder: (context, state) => _buildFadeSlidePage(
          state: state,
          beginOffset: const Offset(0, 0.04),
          child: const AnimationsShowcaseScreen(),
        ),
      ),
      GoRoute(
        path: '/404',
        pageBuilder: (context, state) =>
            _buildFadeSlidePage(state: state, child: const NotFoundScreen()),
      ),
      StatefulShellRoute.indexedStack(
        pageBuilder: (context, state, navigationShell) => _buildStaticPage(
          state: state,
          child: AppShellScreen(navigationShell: navigationShell),
        ),
        branches: [
          StatefulShellBranch(
            navigatorKey: _homeNavigatorKey,
            routes: [
              GoRoute(
                path: '/home',
                pageBuilder: (context, state) =>
                    _buildStaticPage(state: state, child: const HomeScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _eventsNavigatorKey,
            routes: [
              GoRoute(
                path: '/events',
                pageBuilder: (context, state) =>
                    _buildStaticPage(state: state, child: const EventsScreen()),
                routes: [
                  GoRoute(
                    path: ':eventSlug',
                    pageBuilder: (context, state) => _buildFadeSlidePage(
                      state: state,
                      beginOffset: const Offset(0.05, 0),
                      child: EventDetailScreen(
                        eventSlug: state.pathParameters['eventSlug']!,
                      ),
                    ),
                    routes: [
                      GoRoute(
                        path: 'checkout',
                        pageBuilder: (context, state) => _buildFadeSlidePage(
                          state: state,
                          beginOffset: const Offset(0.05, 0),
                          child: CheckoutScreen(
                            eventSlug: state.pathParameters['eventSlug']!,
                          ),
                        ),
                      ),
                      GoRoute(
                        path: 'chat',
                        pageBuilder: (context, state) => _buildFadeSlidePage(
                          state: state,
                          beginOffset: const Offset(0.05, 0),
                          child: ChatScreen(
                            eventSlug: state.pathParameters['eventSlug']!,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _athletesNavigatorKey,
            routes: [
              GoRoute(
                path: '/athletes',
                pageBuilder: (context, state) => _buildStaticPage(
                  state: state,
                  child: AthletesScreen(
                    initialFilters: SearchFilters.fromQueryParameters(
                      state.uri.queryParameters,
                    ),
                  ),
                ),
                routes: [
                  GoRoute(
                    path: ':fighterSlug',
                    pageBuilder: (context, state) => _buildFadeSlidePage(
                      state: state,
                      beginOffset: const Offset(0.05, 0),
                      child: AthleteDetailScreen(
                        fighterSlug: state.pathParameters['fighterSlug']!,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
