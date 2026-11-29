/// Рівень програми тренувань (для фільтра ?level=).
enum Level { beginner, intermediate, advanced }

extension LevelLabel on Level {
  String get label => switch (this) { Level.beginner => 'Початковий', Level.intermediate => 'Середній', Level.advanced => 'Просунутий' };
}

class Exercise {
  const Exercise(this.name, this.sets, this.reps, {this.withWeight = true});
  final String name;
  final int sets;
  final int reps;
  final bool withWeight;
}

class Workout {
  const Workout({required this.id, required this.title, required this.level, required this.exercises, required this.minutes});
  final String id;
  final String title;
  final Level level;
  final List<Exercise> exercises;
  final int minutes;
}

/// Запис підходу в журналі.
class SetLog {
  const SetLog({required this.workoutId, required this.exercise, required this.reps, required this.weightKg, required this.time});
  final String workoutId;
  final String exercise;
  final int reps;
  final double weightKg;
  final DateTime time;
}

/// Тестові дані в пам'яті.
const workouts = <Workout>[
  Workout(id: 'full-body', title: 'Все тіло для старту', level: Level.beginner, minutes: 35, exercises: [
    Exercise('Присідання з гантелями', 3, 12), Exercise('Віджимання', 3, 10, withWeight: false), Exercise('Тяга гантелі в нахилі', 3, 12), Exercise('Планка, с', 3, 40, withWeight: false),
  ]),
  Workout(id: 'push', title: 'Push: груди і плечі', level: Level.intermediate, minutes: 50, exercises: [
    Exercise('Жим лежачи', 4, 8), Exercise('Жим гантелей сидячи', 3, 10), Exercise('Розведення гантелей', 3, 12),
  ]),
  Workout(id: 'legs', title: 'Ноги: сила', level: Level.advanced, minutes: 60, exercises: [
    Exercise('Присідання зі штангою', 5, 5), Exercise('Румунська тяга', 4, 8), Exercise('Випади з гантелями', 3, 10),
  ]),
  Workout(id: 'mobility', title: 'Мобільність і розтяжка', level: Level.beginner, minutes: 20, exercises: [
    Exercise('Котяча спина', 2, 10, withWeight: false), Exercise('Глибокий присід, с', 2, 30, withWeight: false),
  ]),
];

Workout? workoutById(String id) {
  for (final w in workouts) {
    if (w.id == id) return w;
  }
  return null;
}
