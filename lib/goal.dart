/// Fraction of the goal reached, clamped to 0..1.
double progress(double target, double current) {
  if (target <= 0) return 0;
  return (current / target).clamp(0.0, 1.0);
}

/// Whole months needed to reach [target], or null if unreachable.
/// Returns 0 if already reached.
int? monthsToGoal(double target, double current, double monthly) {
  if (current >= target) return 0;
  if (monthly <= 0) return null;
  return ((target - current) / monthly).ceil();
}
