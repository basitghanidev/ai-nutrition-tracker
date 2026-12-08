import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../data/repositories/nutrition_repository.dart';
import '../../../data/services/huggingface_food_service.dart';
import '../../features/favorites/views/favorites_screen.dart';
import '../../features/history/views/daily_history_screen.dart';
import '../../features/home/views/home_screen.dart';
import '../../features/onboarding/views/onboarding_screen.dart';
import '../../features/profile/views/profile_screen.dart';
import '../../features/scan/views/scan_food_screen.dart';
import '../../features/search/views/search_screen.dart';
import '../../features/splash/views/splash_screen.dart';
import '../widgets/scaffold_with_nav_bar.dart';

CustomTransitionPage<void> _fadePage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: const Duration(milliseconds: 220),
    reverseTransitionDuration: const Duration(milliseconds: 180),
    child: child,
    transitionsBuilder: (_, animation, _, child) => FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
      child: child,
    ),
  );
}

CustomTransitionPage<void> _slideUpPage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: const Duration(milliseconds: 260),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    child: child,
    transitionsBuilder: (_, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.12),
          end: Offset.zero,
        ).animate(curved),
        child: FadeTransition(opacity: curved, child: child),
      );
    },
  );
}

/// Declarative GoRouter configuration with smooth transitions and StatefulShellRoute.
GoRouter buildAppRouter({
  required NutritionRepository repository,
  required HuggingFaceFoodService foodService,
  String initialLocation = '/',
  bool enableLiveCamera = true,
}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) =>
            SplashScreen(repository: repository, foodService: foodService),
      ),
      GoRoute(
        path: '/onboarding',
        pageBuilder: (context, state) =>
            _fadePage(state, OnboardingScreen(repository: repository)),
      ),
      GoRoute(
        path: '/scan',
        pageBuilder: (context, state) => _slideUpPage(
          state,
          ScanFoodScreen(
            repository: repository,
            foodService: foodService,
            enableLiveCamera: enableLiveCamera,
          ),
        ),
      ),
      GoRoute(
        path: '/history',
        pageBuilder: (context, state) =>
            _slideUpPage(state, DailyHistoryScreen(repository: repository)),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            ScaffoldWithNavBar(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => HomeScreen(repository: repository),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/search',
                builder: (context, state) => SearchScreen(
                  repository: repository,
                  initialQuery: state.uri.queryParameters['q'],
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/favorites',
                builder: (context, state) =>
                    FavoritesScreen(repository: repository),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => ProfileScreen(
                  repository: repository,
                  foodService: foodService,
                ),
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) =>
        Scaffold(body: Center(child: Text('Route not found: ${state.error}'))),
  );
}
