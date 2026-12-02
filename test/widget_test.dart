import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savings_goal_calculator/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SharedPreferences> pumpApp(
  WidgetTester tester, {
  Map<String, Object> initial = const {},
}) async {
  SharedPreferences.setMockInitialValues(initial);
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = const Size(900, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(SavingsApp(prefs: prefs));
  await tester.pumpAndSettle();
  return prefs;
}

void main() {
  testWidgets('shows months to goal, progress and chart for defaults',
      (tester) async {
    await pumpApp(tester);
    expect(find.text('15 months to goal (1 year 3 months)'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.byKey(const Key('chart')), findsOneWidget);
    expect(find.textContaining('25.0% saved'), findsOneWidget);
    final bar = tester.widget<LinearProgressIndicator>(
        find.byKey(const Key('progress')));
    expect(bar.value, 0.25);
  });

  testWidgets('updates when inputs change', (tester) async {
    await pumpApp(tester);
    await tester.enterText(find.byKey(const Key('monthly')), '1000');
    await tester.pump();
    expect(find.textContaining('8 months to goal'), findsOneWidget);
  });

  testWidgets('goal already reached', (tester) async {
    await pumpApp(tester);
    await tester.enterText(find.byKey(const Key('current')), '20000');
    await tester.pump();
    expect(find.text('Goal reached!'), findsOneWidget);
    final bar = tester.widget<LinearProgressIndicator>(
        find.byKey(const Key('progress')));
    expect(bar.value, 1.0);
  });

  testWidgets('zero contribution is flagged as unreachable', (tester) async {
    await pumpApp(tester);
    await tester.enterText(find.byKey(const Key('monthly')), '0');
    await tester.pump();
    expect(find.textContaining('Not reachable'), findsOneWidget);
  });

  testWidgets('validation errors hide the plan', (tester) async {
    await pumpApp(tester);
    await tester.enterText(find.byKey(const Key('target')), '');
    await tester.pump();
    expect(find.text('Required'), findsOneWidget);
    expect(find.byKey(const Key('chart')), findsNothing);
    expect(find.byKey(const Key('save')), findsNothing);

    await tester.enterText(find.byKey(const Key('target')), '0');
    await tester.pump();
    expect(find.text('Must be greater than 0'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('target')), '1000');
    await tester.enterText(find.byKey(const Key('rate')), '99');
    await tester.pump();
    expect(find.text('Rate must be between 0 and 50'), findsOneWidget);
  });

  testWidgets('deadline shows required monthly contribution', (tester) async {
    await pumpApp(tester);
    await tester.enterText(find.byKey(const Key('deadline')), '30');
    await tester.pump();
    expect(find.text('To finish in 30 months, save 250.00 per month'),
        findsOneWidget);
  });

  testWidgets('interest shortens the plan', (tester) async {
    await pumpApp(tester);
    await tester.enterText(find.byKey(const Key('rate')), '12');
    await tester.pump();
    expect(find.byKey(const Key('interest')), findsOneWidget);
    expect(find.text('15 months to goal (1 year 3 months)'), findsNothing);
  });

  testWidgets('save, list, reopen and delete a goal', (tester) async {
    final prefs = await pumpApp(tester);
    await tester.tap(find.byKey(const Key('save')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('goal-name')), 'Car');
    await tester.tap(find.byKey(const Key('confirm-save')));
    await tester.pumpAndSettle();
    expect(find.text('Goal saved'), findsOneWidget);
    expect(prefs.getString('goals'), contains('"name":"Car"'));

    await tester.tap(find.byKey(const Key('nav-goals')));
    await tester.pumpAndSettle();
    expect(find.text('Car'), findsOneWidget);
    expect(find.textContaining('25.0% of 10,000.00'), findsOneWidget);

    await tester.tap(find.byKey(const Key('goal-0')));
    await tester.pumpAndSettle();
    expect(find.text('15 months to goal (1 year 3 months)'), findsOneWidget);

    await tester.tap(find.byKey(const Key('nav-goals')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('delete-0')));
    await tester.pumpAndSettle();
    expect(find.text('No saved goals yet'), findsOneWidget);
    expect(prefs.getString('goals'), '[]');
  });

  testWidgets('saving under the same name replaces the goal', (tester) async {
    final prefs = await pumpApp(tester);
    for (final monthly in ['500', '1000']) {
      await tester.enterText(find.byKey(const Key('monthly')), monthly);
      await tester.pump();
      await tester.tap(find.byKey(const Key('save')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('goal-name')), 'Car');
      await tester.tap(find.byKey(const Key('confirm-save')));
      await tester.pumpAndSettle();
    }
    expect('"name":"Car"'.allMatches(prefs.getString('goals')!).length, 1);
  });

  testWidgets('theme toggle persists', (tester) async {
    final prefs = await pumpApp(tester);
    await tester.tap(find.byKey(const Key('theme')));
    await tester.pump();
    expect(prefs.getString('theme_mode'), 'light');
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.light,
    );
  });

  testWidgets('chart and progress expose semantics', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester);
    expect(find.bySemanticsLabel(RegExp('Projected balance chart')),
        findsOneWidget);
    expect(find.bySemanticsLabel('Savings progress'), findsOneWidget);
    handle.dispose();
  });
}
