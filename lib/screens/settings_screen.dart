import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../state/app_state.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Налаштування')),
        body: ListenableBuilder(
          listenable: appState,
          builder: (context, _) => ListView(children: [
            ListTile(leading: const Icon(Icons.flag), title: const Text('Ціль'), subtitle: Text(appState.goal ?? '—')),
            ListTile(
              leading: const Icon(Icons.restart_alt),
              title: const Text('Змінити ціль (пройти онбординг знову)'),
              onTap: appState.resetGoal,                       // redirect сам відкриє /onboarding
            ),
            ListTile(leading: const Icon(Icons.link), title: const Text('Перевірити невідому адресу'), onTap: () => context.go('/no/such/page')),
          ]),
        ),
      );
}
