import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/workout.dart';
import '../state/app_state.dart';
import 'error_screen.dart';

/// Вправа + форма запису підходу. Вага — з екрана вибору (`push<double>` → `pop(value)`).
/// PopScope: з незбереженими змінами вийти можна лише після підтвердження.
class ExerciseScreen extends StatefulWidget {
  const ExerciseScreen({super.key, required this.workoutId, required this.index});
  final String workoutId;
  final int index;

  @override
  State<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends State<ExerciseScreen> {
  final _reps = TextEditingController();
  double? _weight;
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    _reps.addListener(() => setState(() => _dirty = _reps.text.isNotEmpty || _weight != null));
  }

  @override
  void dispose() {
    _reps.dispose();
    super.dispose();
  }

  Future<void> _pickWeight() async {
    final w = await context.push<double>('/weight?current=${_weight ?? 20}');
    if (w != null) setState(() { _weight = w; _dirty = true; });
  }

  void _save(Workout wk, Exercise e) {
    final reps = int.tryParse(_reps.text);
    if (reps == null || reps <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Вкажіть кількість повторів')));
      return;
    }
    appState.addSet(SetLog(workoutId: wk.id, exercise: e.name, reps: reps, weightKg: e.withWeight ? (_weight ?? 0) : 0, time: DateTime.now()));
    setState(() { _reps.clear(); _dirty = false; });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Підхід записано: $reps × ${_weight ?? 0} кг')));
  }

  Future<bool> _confirmLeave() async =>
      await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('Незбережений підхід'),
          content: const Text('Вийти без збереження?'),
          actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Залишитись')), FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Вийти'))],
        ),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    final wk = workoutById(widget.workoutId);
    if (wk == null || widget.index < 0 || widget.index >= wk.exercises.length) {
      return ErrorScreen(uri: '/workouts/${widget.workoutId}/exercise/${widget.index}', message: 'Такої вправи немає');
    }
    final e = wk.exercises[widget.index];
    final done = appState.log.where((s) => s.workoutId == wk.id && s.exercise == e.name).length;
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmLeave() && context.mounted) {
          setState(() => _dirty = false);
          context.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(e.name)),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Text('${e.sets} підходи × ${e.reps} повторів · виконано підходів: $done', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 16),
          TextField(controller: _reps, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Повтори', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          if (e.withWeight)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.scale),
              title: Text(_weight == null ? 'Вага не обрана' : 'Вага: ${_weight!.toStringAsFixed(1)} кг', key: const Key('weightLabel')),
              trailing: OutlinedButton(onPressed: _pickWeight, child: const Text('Обрати вагу')),
            ),
          const SizedBox(height: 16),
          FilledButton.icon(onPressed: () => _save(wk, e), icon: const Icon(Icons.check), label: const Text('Записати підхід')),
        ]),
      ),
    );
  }
}
