import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Оболонка з нижньою навігацією. IndexedStack зберігає стан кожної вкладки (відкриту вправу, прокрутку).
class ScaffoldWithNav extends StatelessWidget {
  const ScaffoldWithNav({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: shell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: shell.currentIndex,
          // повторне натискання активної вкладки — повернення до її кореня
          onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.fitness_center), label: 'Тренування'),
            NavigationDestination(icon: Icon(Icons.show_chart), label: 'Прогрес'),
            NavigationDestination(icon: Icon(Icons.settings), label: 'Налаштування'),
          ],
        ),
      );
}
