import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'router.dart';
import 'state/app_state.dart';

/// ПР7, варіант 3 «Фітнес-трекер». Марчук Богдан Ігорович, АЛК-43.
void main() {
  usePathUrlStrategy();                                  // web: адреси без #, deep link = звичайний URL
  runApp(FitnessApp());
}

class FitnessApp extends StatelessWidget {
  FitnessApp({super.key, String initialLocation = '/workouts'}) : _router = buildRouter(appState, initialLocation: initialLocation);
  final dynamic _router;

  @override
  Widget build(BuildContext context) => MaterialApp.router(
        title: 'Фітнес-трекер',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.deepOrange, useMaterial3: true),
        routerConfig: _router,
      );
}
