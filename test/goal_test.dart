import 'package:flutter_test/flutter_test.dart';
import 'package:savings_goal_calculator/goal.dart';
import 'package:savings_goal_calculator/saved_goal.dart';
import 'package:savings_goal_calculator/store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('progress is clamped', () {
    expect(progress(100, 25), 0.25);
    expect(progress(100, 250), 1.0);
    expect(progress(0, 10), 0);
  });

  test('monthsToGoal without interest', () {
    expect(monthsToGoal(10000, 2500, 500), 15);
    expect(monthsToGoal(100, 200, 10), 0);
    expect(monthsToGoal(100, 0, 0), isNull);
    expect(monthsToGoal(100, 0, 30), 4);
  });

  test('monthsToGoal with interest is never slower', () {
    final plain = monthsToGoal(10000, 2500, 200)!;
    final withInterest = monthsToGoal(10000, 2500, 200, annualRatePct: 6)!;
    expect(withInterest, lessThan(plain));
    expect(monthsToGoal(1000, 100, 0, annualRatePct: 5), isNotNull);
    expect(monthsToGoal(1e9, 1, 1), isNull);
  });

  test('projectBalances', () {
    final b = projectBalances(100, 50, 0, 3);
    expect(b, [100, 150, 200, 250]);
    final c = projectBalances(1200, 0, 12, 1);
    expect(c.last, closeTo(1212, 1e-9));
  });

  test('requiredMonthly', () {
    expect(requiredMonthly(1200, 0, 12), 100);
    expect(requiredMonthly(100, 200, 12), 0);
    final m = requiredMonthly(10000, 1000, 24, annualRatePct: 6);
    final b = projectBalances(1000, m, 6, 24);
    expect(b.last, closeTo(10000, 0.01));
  });

  test('formatting', () {
    expect(formatMonths(0), '0 months');
    expect(formatMonths(1), '1 month');
    expect(formatMonths(15), '1 year 3 months');
    expect(formatMonths(24), '2 years');
    expect(formatMonthYear(DateTime(2026, 11, 15), 3), 'Feb 2027');
    expect(formatMoney(1234567.891), '1,234,567.89');
    expect(formatMoney(5), '5.00');
  });

  test('validators', () {
    expect(validateMoney('', required: true), 'Required');
    expect(validateMoney(''), isNull);
    expect(validateMoney('0', positive: true), 'Must be greater than 0');
    expect(validateMoney('1.2.3'), 'Enter a valid number');
    expect(validateMoney('1e13'), 'Amount is too large');
    expect(validateMoney('50'), isNull);
    expect(validateRate('60'), isNotNull);
    expect(validateRate('4.5'), isNull);
    expect(validateRate(''), isNull);
    expect(validateMonths('0'), isNotNull);
    expect(validateMonths('1201'), isNotNull);
    expect(validateMonths('12'), isNull);
    expect(validateMonths('1.5'), 'Whole months only');
  });

  test('saved goals persist', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = ListStore<SavedGoal>(
      prefs: prefs,
      key: 'g',
      fromJson: SavedGoal.fromJson,
      toJson: (g) => g.toJson(),
    );
    final g = SavedGoal(
      name: 'Car',
      target: 10000,
      current: 2500,
      monthly: 500,
      ratePct: 0,
      savedAt: DateTime(2026, 1, 2, 3, 4),
    );
    await store.save([g]);
    final back = store.load().single;
    expect(back.name, 'Car');
    expect(back.months, 15);
    expect(back.subtitle, '25.0% of 10,000.00 · 1 year 3 months');
    await prefs.setString('g', '[{"bad":1}]');
    expect(store.load(), isEmpty);
  });
}
