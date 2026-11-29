import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'screens/error_screen.dart';
import 'screens/exercise_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/scaffold_with_nav.dart';
import 'screens/settings_screen.dart';
import 'screens/weight_picker_screen.dart';
import 'screens/workout_screen.dart';
import 'screens/workouts_screen.dart';
import 'state/app_state.dart';

/// Карта маршрутів (див. README):
///  /onboarding?from=<адреса>          — онбординг (вибір цілі)
///  /workouts?level=<рівень>            — список програм з фільтром (параметр запиту)
///  /workouts/:workoutId                — програма (параметр шляху)
///  /workouts/:workoutId/exercise/:index — вправа + форма підходу (потрібен онбординг)
///  /weight?current=<кг>                — вибір ваги, повертає double через pop
///  /progress, /settings                — інші вкладки
GoRouter buildRouter(AppState state, {String initialLocation = '/workouts'}) => GoRouter(
      initialLocation: initialLocation,
      refreshListenable: state,                                      // ціль змінилась → redirect перераховується
      errorBuilder: (context, s) => ErrorScreen(uri: s.uri.toString()),
      redirect: (context, s) {
        final goingOnboarding = s.matchedLocation == '/onboarding';
        if (!state.onboarded && !goingOnboarding) {
          // запам'ятовуємо, куди йшов користувач (зокрема з deep link)
          return Uri(path: '/onboarding', queryParameters: {'from': s.uri.toString()}).toString();
        }
        if (state.onboarded && goingOnboarding) {
          return s.uri.queryParameters['from'] ?? '/workouts';        // повернення на початкову адресу
        }
        return null;
      },
      routes: [
        GoRoute(path: '/onboarding', builder: (context, s) => const OnboardingScreen()),
        GoRoute(
          path: '/weight',
          builder: (context, s) => WeightPickerScreen(initial: double.tryParse(s.uri.queryParameters['current'] ?? '') ?? 20),
        ),
        StatefulShellRoute.indexedStack(
          builder: (context, s, shell) => ScaffoldWithNav(shell: shell),
          branches: [
            StatefulShellBranch(routes: [
              GoRoute(
                path: '/workouts',
                builder: (context, s) => WorkoutsScreen(level: s.uri.queryParameters['level']),
                routes: [
                  GoRoute(
                    path: ':workoutId',
                    builder: (context, s) => WorkoutScreen(workoutId: s.pathParameters['workoutId']!),
                    routes: [
                      GoRoute(
                        path: 'exercise/:index',
                        builder: (context, s) => ExerciseScreen(workoutId: s.pathParameters['workoutId']!, index: int.tryParse(s.pathParameters['index']!) ?? -1),
                      ),
                    ],
                  ),
                ],
              ),
            ]),
            StatefulShellBranch(routes: [GoRoute(path: '/progress', builder: (context, s) => const ProgressScreen())]),
            StatefulShellBranch(routes: [GoRoute(path: '/settings', builder: (context, s) => const SettingsScreen())]),
          ],
        ),
      ],
    );

/// Невелика допомога для екранів.
extension GoRouterContext on BuildContext {
  AppState get app => appState;
}
