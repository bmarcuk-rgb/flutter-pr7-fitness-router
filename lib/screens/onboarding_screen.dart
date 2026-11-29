import 'package:flutter/material.dart';

import '../state/app_state.dart';

/// Онбординг: вибір цілі. Після вибору redirect сам поверне на адресу з ?from=.
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  static const goals = ['Схуднути', 'Набрати силу', 'Бути в тонусі', 'Підготуватися до змагань'];

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Ласкаво просимо!')),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          Text('Оберіть ціль — під неї підберемо програми', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 16),
          for (final g in goals)
            Card(child: ListTile(leading: const Icon(Icons.flag_outlined), title: Text(g), trailing: const Icon(Icons.chevron_right), onTap: () => appState.chooseGoal(g))),
        ]),
      );
}
