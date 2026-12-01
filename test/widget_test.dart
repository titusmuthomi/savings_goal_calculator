import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savings_goal_calculator/goal.dart';
import 'package:savings_goal_calculator/main.dart';

void main() {
  test('goal math', () {
    expect(monthsToGoal(10000, 2500, 500), 15);
    expect(monthsToGoal(100, 200, 10), 0);
    expect(monthsToGoal(100, 0, 0), isNull);
    expect(progress(100, 25), 0.25);
  });

  testWidgets('shows months to goal for defaults', (tester) async {
    await tester.pumpWidget(const SavingsApp());
    expect(find.text('15 months to goal'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });
}
