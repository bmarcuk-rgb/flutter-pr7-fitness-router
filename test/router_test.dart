import 'package:fitness_router/router.dart';
import 'package:fitness_router/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

Future<GoRouter> pumpApp(WidgetTester t, String location) async {
  t.view.physicalSize = const Size(420, 900);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final r = buildRouter(appState, initialLocation: location);
  await t.pumpWidget(MaterialApp.router(routerConfig: r));
  await t.pumpAndSettle();
  return r;
}

void main() {
  setUp(appState.resetGoal);

  testWidgets('deep link до онбордингу → онбординг → повернення на ту саму адресу', (t) async {
    final r = await pumpApp(t, '/workouts/push');
    expect(find.text('Ласкаво просимо!'), findsOneWidget);
    expect(r.routerDelegate.currentConfiguration.uri.queryParameters['from'], '/workouts/push');
    await t.tap(find.text('Набрати силу'));
    await t.pumpAndSettle();
    expect(find.text('Push: груди і плечі'), findsOneWidget);
  });

  testWidgets('фільтр ?level= і невідома адреса (errorBuilder)', (t) async {
    appState.chooseGoal('x');
    final r = await pumpApp(t, '/workouts?level=advanced');
    expect(find.text('Ноги: сила'), findsOneWidget);
    expect(find.text('Все тіло для старту'), findsNothing);
    r.go('/no/such/page');
    await t.pumpAndSettle();
    expect(find.text('Сторінку не знайдено'), findsOneWidget);
  });

  testWidgets('вага повертається на екран вправи; PopScope питає підтвердження', (t) async {
    appState.chooseGoal('x');
    await pumpApp(t, '/workouts/full-body');
    await t.tap(find.text('Присідання з гантелями'));
    await t.pumpAndSettle();
    await t.tap(find.text('Обрати вагу'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('плюс 2,5'));
    await t.tap(find.byTooltip('плюс 2,5'));
    await t.pump();
    await t.tap(find.text('Готово'));
    await t.pumpAndSettle();
    expect(find.text('Вага: 25.0 кг'), findsOneWidget);
    await t.enterText(find.byType(TextField), '12');
    await t.pump();
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    expect(find.text('Незбережений підхід'), findsOneWidget);
  });

  testWidgets('стан вкладки «Тренування» зберігається при перемиканні', (t) async {
    appState.chooseGoal('x');
    await pumpApp(t, '/workouts/legs/exercise/1');
    expect(find.text('Румунська тяга'), findsWidgets);
    await t.tap(find.text('Прогрес'));
    await t.pumpAndSettle();
    expect(find.text('Тиждень'), findsOneWidget);
    await t.tap(find.text('Тренування'));
    await t.pumpAndSettle();
    expect(find.text('Румунська тяга'), findsWidgets);
  });
}
