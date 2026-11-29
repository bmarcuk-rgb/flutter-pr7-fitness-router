import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/workout.dart';

/// Список програм з фільтром за рівнем — параметр запиту ?level=.
class WorkoutsScreen extends StatelessWidget {
  const WorkoutsScreen({super.key, this.level});
  final String? level;

  @override
  Widget build(BuildContext context) {
    final list = level == null ? workouts : workouts.where((w) => w.level.name == level).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Тренування')),
      body: Column(children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.all(8),
          child: Row(children: [
            Padding(padding: const EdgeInsets.only(right: 6), child: ChoiceChip(label: const Text('Усі'), selected: level == null, onSelected: (_) => context.go('/workouts'))),
            for (final l in Level.values)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(label: Text(l.label), selected: level == l.name, onSelected: (_) => context.go('/workouts?level=${l.name}')),
              ),
          ]),
        ),
        Expanded(
          child: ListView(children: [
            for (final w in list)
              ListTile(
                leading: CircleAvatar(child: Text('${w.exercises.length}')),
                title: Text(w.title),
                subtitle: Text('${w.level.label} · ${w.minutes} хв'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.go('/workouts/${w.id}'),
              ),
          ]),
        ),
      ]),
    );
  }
}
