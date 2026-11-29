import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/workout.dart';
import 'error_screen.dart';

/// Програма тренування (параметр шляху :workoutId).
class WorkoutScreen extends StatelessWidget {
  const WorkoutScreen({super.key, required this.workoutId});
  final String workoutId;

  @override
  Widget build(BuildContext context) {
    final w = workoutById(workoutId);
    if (w == null) return ErrorScreen(uri: '/workouts/$workoutId', message: 'Програму «$workoutId» не знайдено');
    return Scaffold(
      appBar: AppBar(title: Text(w.title)),
      body: ListView(children: [
        ListTile(leading: const Icon(Icons.timer_outlined), title: Text('${w.minutes} хв · ${w.level.label}')),
        const Divider(),
        for (final (i, e) in w.exercises.indexed)
          ListTile(
            leading: CircleAvatar(child: Text('${i + 1}')),
            title: Text(e.name),
            subtitle: Text('${e.sets} × ${e.reps}'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go('/workouts/${w.id}/exercise/$i'),
          ),
      ]),
    );
  }
}
