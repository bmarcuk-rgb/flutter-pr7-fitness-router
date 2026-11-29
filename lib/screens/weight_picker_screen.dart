import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Вибір ваги з кроком 2,5 кг. Повертає значення: context.pop(value).
class WeightPickerScreen extends StatefulWidget {
  const WeightPickerScreen({super.key, required this.initial});
  final double initial;

  @override
  State<WeightPickerScreen> createState() => _WeightPickerScreenState();
}

class _WeightPickerScreenState extends State<WeightPickerScreen> {
  static const step = 2.5;
  late double _w = (widget.initial / step).round() * step;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Вага')),
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('${_w.toStringAsFixed(1)} кг', style: Theme.of(context).textTheme.displayMedium),
            const SizedBox(height: 16),
            Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton.filledTonal(tooltip: 'мінус 2,5', onPressed: _w > 0 ? () => setState(() => _w -= step) : null, icon: const Icon(Icons.remove)),
              const SizedBox(width: 24),
              IconButton.filled(tooltip: 'плюс 2,5', onPressed: () => setState(() => _w += step), icon: const Icon(Icons.add)),
            ]),
            Slider(value: _w.clamp(0, 200), max: 200, divisions: 80, label: '${_w.toStringAsFixed(1)} кг', onChanged: (v) => setState(() => _w = v)),
            const SizedBox(height: 16),
            FilledButton(onPressed: () => context.pop(_w), child: const Text('Готово')),
          ]),
        ),
      );
}
