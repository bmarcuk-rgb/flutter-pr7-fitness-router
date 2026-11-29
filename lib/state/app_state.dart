import 'package:flutter/foundation.dart';

import '../models/workout.dart';

/// Стан застосунку: ціль користувача (онбординг) і журнал підходів.
/// Є refreshListenable для GoRouter: при зміні цілі redirect перераховується.
class AppState extends ChangeNotifier {
  String? _goal;
  final List<SetLog> _log = [];

  String? get goal => _goal;
  bool get onboarded => _goal != null;
  List<SetLog> get log => List.unmodifiable(_log);

  void chooseGoal(String goal) {
    _goal = goal;
    notifyListeners();
  }

  void resetGoal() {
    _goal = null;
    notifyListeners();
  }

  void addSet(SetLog s) {
    _log.add(s);
    notifyListeners();
  }

  /// Сумарний тоннаж (кг × повтори) за останні [days] днів — для вкладки «Прогрес».
  double volume(int days, {DateTime? now}) {
    final from = (now ?? DateTime.now()).subtract(Duration(days: days));
    return _log.where((s) => s.time.isAfter(from)).fold(0, (a, s) => a + s.weightKg * s.reps);
  }
}

final appState = AppState();
