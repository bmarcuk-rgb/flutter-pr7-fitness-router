import 'package:flutter/material.dart';

import '../state/app_state.dart';

/// «Прогрес» з TabBar «Тиждень / Місяць».
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) => DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(title: const Text('Прогрес'), bottom: const TabBar(tabs: [Tab(text: 'Тиждень'), Tab(text: 'Місяць')])),
          body: ListenableBuilder(
            listenable: appState,
            builder: (context, _) => TabBarView(children: [_Period(days: 7), _Period(days: 30)]),
          ),
        ),
      );
}

class _Period extends StatelessWidget {
  const _Period({required this.days});
  final int days;

  @override
  Widget build(BuildContext context) {
    final from = DateTime.now().subtract(Duration(days: days));
    final sets = appState.log.where((s) => s.time.isAfter(from)).toList();
    return ListView(padding: const EdgeInsets.all(16), children: [
      Card(child: ListTile(leading: const Icon(Icons.fitness_center), title: Text('Підходів: ${sets.length}'), subtitle: Text('Тоннаж: ${appState.volume(days).toStringAsFixed(1)} кг'))),
      if (appState.goal != null) Card(child: ListTile(leading: const Icon(Icons.flag), title: Text('Ціль: ${appState.goal}'))),
      for (final s in sets.reversed) ListTile(dense: true, title: Text(s.exercise), trailing: Text('${s.reps} × ${s.weightKg.toStringAsFixed(1)} кг')),
      if (sets.isEmpty) const Padding(padding: EdgeInsets.all(16), child: Text('За цей період підходів ще немає')),
    ]);
  }
}
