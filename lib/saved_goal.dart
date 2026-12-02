import 'goal.dart';
import 'theme.dart';

class SavedGoal {
  const SavedGoal({
    required this.name,
    required this.target,
    required this.current,
    required this.monthly,
    required this.ratePct,
    required this.savedAt,
  });

  final String name;
  final double target;
  final double current;
  final double monthly;
  final double ratePct;
  final DateTime savedAt;

  double get progressFraction => progress(target, current);

  int? get months =>
      monthsToGoal(target, current, monthly, annualRatePct: ratePct);

  String get subtitle {
    final m = months;
    final eta = m == null
        ? 'no end date'
        : m == 0
            ? 'goal reached'
            : formatMonths(m);
    return '${(progressFraction * 100).toStringAsFixed(1)}% of '
        '${formatMoney(target)} · $eta';
  }

  String get savedLabel => 'Saved ${formatTimestamp(savedAt)}';

  Map<String, dynamic> toJson() => {
        'name': name,
        'target': target,
        'current': current,
        'monthly': monthly,
        'ratePct': ratePct,
        'savedAt': savedAt.toIso8601String(),
      };

  factory SavedGoal.fromJson(Map<String, dynamic> j) => SavedGoal(
        name: j['name'] as String,
        target: (j['target'] as num).toDouble(),
        current: (j['current'] as num).toDouble(),
        monthly: (j['monthly'] as num).toDouble(),
        ratePct: (j['ratePct'] as num).toDouble(),
        savedAt: DateTime.parse(j['savedAt'] as String),
      );
}
