import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// errorBuilder: невідома адреса або неіснуючий запис.
class ErrorScreen extends StatelessWidget {
  const ErrorScreen({super.key, required this.uri, this.message});
  final String uri;
  final String? message;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Сторінку не знайдено')),
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.search_off, size: 64),
            const SizedBox(height: 12),
            Text(message ?? 'Адреси «$uri» немає', textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: () => context.go('/workouts'), child: const Text('До тренувань')),
          ]),
        ),
      );
}
