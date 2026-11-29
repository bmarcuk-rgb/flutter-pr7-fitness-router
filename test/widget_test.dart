import 'package:fitness_router/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('застосунок стартує з онбордингу', (t) async {
    await t.pumpWidget(FitnessApp());
    await t.pumpAndSettle();
    expect(find.text('Ласкаво просимо!'), findsOneWidget);
  });
}
