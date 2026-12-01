import 'dart:math' as math;

const int maxMonths = 1200; // 100 years
const double maxMoney = 1e12;

/// Fraction of the goal reached, clamped to 0..1.
double progress(double target, double current) {
  if (target <= 0) return 0;
  return (current / target).clamp(0.0, 1.0);
}

double _monthlyRate(double annualRatePct) => annualRatePct / 100 / 12;

/// Balance after one month: interest is earned first, then the contribution
/// is added at the end of the month.
double _step(double balance, double monthly, double annualRatePct) =>
    balance * (1 + _monthlyRate(annualRatePct)) + monthly;

/// Whole months needed to reach [target], or null if unreachable within
/// [maxMonths]. Returns 0 if already reached.
int? monthsToGoal(
  double target,
  double current,
  double monthly, {
  double annualRatePct = 0,
}) {
  if (current >= target) return 0;
  if (monthly <= 0 && annualRatePct <= 0) return null;
  var balance = current;
  for (var m = 1; m <= maxMonths; m++) {
    balance = _step(balance, monthly, annualRatePct);
    if (balance >= target - 1e-9) return m;
  }
  return null;
}

/// Balances at month 0..[months] inclusive (length months + 1).
List<double> projectBalances(
  double current,
  double monthly,
  double annualRatePct,
  int months,
) {
  final out = <double>[current];
  var balance = current;
  for (var m = 0; m < months; m++) {
    balance = _step(balance, monthly, annualRatePct);
    out.add(balance);
  }
  return out;
}

/// Monthly contribution needed to reach [target] in exactly [months].
double requiredMonthly(
  double target,
  double current,
  int months, {
  double annualRatePct = 0,
}) {
  if (months <= 0) return math.max(0, target - current);
  final r = _monthlyRate(annualRatePct);
  if (r == 0) return math.max(0, (target - current) / months);
  final g = math.pow(1 + r, months).toDouble();
  return math.max(0, (target - current * g) * r / (g - 1));
}

/// "1 year 3 months", "5 months", "1 month", "0 months".
String formatMonths(int months) {
  final y = months ~/ 12;
  final m = months % 12;
  final parts = <String>[
    if (y > 0) '$y ${y == 1 ? 'year' : 'years'}',
    if (m > 0 || y == 0) '$m ${m == 1 ? 'month' : 'months'}',
  ];
  return parts.join(' ');
}

const _monthNames = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec', //
];

/// "Mar 2028" for [months] months after [from].
String formatMonthYear(DateTime from, int months) {
  final d = DateTime(from.year, from.month + months, 1);
  return '${_monthNames[d.month - 1]} ${d.year}';
}

/// Formats with thousands separators, e.g. 1234567.891 -> 1,234,567.89.
String formatMoney(double v, {int decimals = 2}) {
  final parts = v.toStringAsFixed(decimals).split('.');
  final whole = parts[0]
      .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',');
  return parts.length > 1 ? '$whole.${parts[1]}' : whole;
}

/// Parses a non-negative finite number; null if invalid.
double? parseMoney(String text) {
  final v = double.tryParse(text.trim());
  if (v == null || !v.isFinite || v < 0) return null;
  return v;
}

/// Error for a money field. Empty is an error only when [required].
/// [positive] additionally rejects zero.
String? validateMoney(String text,
    {bool required = false, bool positive = false}) {
  if (text.trim().isEmpty) return required ? 'Required' : null;
  final v = parseMoney(text);
  if (v == null) return 'Enter a valid number';
  if (positive && v == 0) return 'Must be greater than 0';
  if (v > maxMoney) return 'Amount is too large';
  return null;
}

/// Error for the optional annual interest rate (0-50 %).
String? validateRate(String text) {
  if (text.trim().isEmpty) return null;
  final v = double.tryParse(text.trim());
  if (v == null || !v.isFinite) return 'Enter a valid number';
  if (v < 0 || v > 50) return 'Rate must be between 0 and 50';
  return null;
}

/// Error for the optional deadline in months (1-1200).
String? validateMonths(String text) {
  if (text.trim().isEmpty) return null;
  final v = int.tryParse(text.trim());
  if (v == null) return 'Whole months only';
  if (v < 1 || v > maxMonths) return 'Must be between 1 and $maxMonths';
  return null;
}
