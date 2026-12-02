import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'chart.dart';
import 'goal.dart';
import 'saved_goal.dart';
import 'theme.dart';

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key, required this.onSave, this.initial});

  /// Called with the finished goal when the user saves it.
  final void Function(SavedGoal goal) onSave;
  final SavedGoal? initial;

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  static String _num(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();

  late final _target =
      TextEditingController(text: _num(widget.initial?.target ?? 10000));
  late final _current =
      TextEditingController(text: _num(widget.initial?.current ?? 2500));
  late final _monthly =
      TextEditingController(text: _num(widget.initial?.monthly ?? 500));
  late final _rate = TextEditingController(
      text: (widget.initial?.ratePct ?? 0) == 0
          ? ''
          : _num(widget.initial!.ratePct));
  final _deadline = TextEditingController();

  @override
  void dispose() {
    _target.dispose();
    _current.dispose();
    _monthly.dispose();
    _rate.dispose();
    _deadline.dispose();
    super.dispose();
  }

  Widget _field(
    Key key,
    TextEditingController c,
    String label,
    String? error, {
    bool integer = false,
    String? prefix,
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          key: key,
          controller: c,
          keyboardType: TextInputType.numberWithOptions(decimal: !integer),
          inputFormatters: [
            FilteringTextInputFormatter.allow(
                RegExp(integer ? r'[0-9]' : r'[0-9.]')),
          ],
          decoration: InputDecoration(
            labelText: label,
            errorText: error,
            prefixText: prefix,
            border: kFieldBorder,
          ),
          onChanged: (_) => setState(() {}),
        ),
      );

  Future<void> _promptSave(SavedGoal draft) async {
    final nameController =
        TextEditingController(text: widget.initial?.name ?? '');
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Save goal'),
        content: TextField(
          key: const Key('goal-name'),
          controller: nameController,
          autofocus: true,
          maxLength: 40,
          decoration: const InputDecoration(
            labelText: 'Goal name',
            border: kFieldBorder,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            key: const Key('confirm-save'),
            onPressed: () => Navigator.pop(ctx, nameController.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    // Not disposed: the dialog's exit animation may still read it.
    if (name == null || !mounted) return;
    widget.onSave(SavedGoal(
      name: name.isEmpty ? 'My goal' : name,
      target: draft.target,
      current: draft.current,
      monthly: draft.monthly,
      ratePct: draft.ratePct,
      savedAt: DateTime.now(),
    ));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Goal saved')));
  }

  @override
  Widget build(BuildContext context) {
    final targetError = validateMoney(_target.text, required: true, positive: true);
    final currentError = validateMoney(_current.text);
    final monthlyError = validateMoney(_monthly.text);
    final rateError = validateRate(_rate.text);
    final deadlineError = validateMonths(_deadline.text);
    final valid = targetError == null &&
        currentError == null &&
        monthlyError == null &&
        rateError == null;

    final children = <Widget>[
      _field(const Key('target'), _target, 'Target amount', targetError),
      _field(const Key('current'), _current, 'Current savings', currentError),
      _field(const Key('monthly'), _monthly, 'Monthly contribution',
          monthlyError),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _field(const Key('rate'), _rate,
                'Annual interest % (optional)', rateError),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _field(const Key('deadline'), _deadline,
                'Deadline, months (optional)', deadlineError,
                integer: true),
          ),
        ],
      ),
    ];

    if (!valid) {
      children.add(const Text('Fix the highlighted fields to see your plan',
          key: Key('summary')));
    } else {
      final target = parseMoney(_target.text)!;
      final current = parseMoney(_current.text) ?? 0;
      final monthly = parseMoney(_monthly.text) ?? 0;
      final rate = double.tryParse(_rate.text.trim()) ?? 0;
      final pct = progress(target, current);
      final months = monthsToGoal(target, current, monthly,
          annualRatePct: rate);
      final theme = Theme.of(context);
      final scheme = theme.colorScheme;

      final summary = months == null
          ? 'Not reachable within 100 years - increase your monthly contribution'
          : months == 0
              ? 'Goal reached!'
              : '$months months to goal (${formatMonths(months)})';

      final horizon = months == null ? 60 : (months < 1 ? 1 : months);
      final balances = projectBalances(current, monthly, rate, horizon);
      final deadline = deadlineError == null && _deadline.text.trim().isNotEmpty
          ? int.parse(_deadline.text.trim())
          : null;

      children.addAll([
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            key: const Key('progress'),
            value: pct,
            minHeight: 14,
            semanticsLabel: 'Savings progress',
            semanticsValue: '${(pct * 100).round()} percent',
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${(pct * 100).toStringAsFixed(1)}% saved · '
          '${formatMoney(current)} of ${formatMoney(target)}',
          key: const Key('percent'),
        ),
        const SizedBox(height: 16),
        Card(
          color: scheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  summary,
                  key: const Key('summary'),
                  style: theme.textTheme.titleLarge
                      ?.copyWith(color: scheme.onPrimaryContainer),
                ),
                if (months != null && months > 0) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Estimated: ${formatMonthYear(DateTime.now(), months)}',
                    key: const Key('eta'),
                    style: TextStyle(color: scheme.onPrimaryContainer),
                  ),
                  Text(
                    'Interest earned: ${formatMoney(balances.last - current - monthly * months)}',
                    key: const Key('interest'),
                    style: TextStyle(color: scheme.onPrimaryContainer),
                  ),
                ],
                if (deadline != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'To finish in $deadline months, save '
                    '${formatMoney(requiredMonthly(target, current, deadline, annualRatePct: rate))}'
                    ' per month',
                    key: const Key('required'),
                    style: TextStyle(color: scheme.onPrimaryContainer),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text('Projected balance', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        SizedBox(
          height: 180,
          child: Semantics(
            label: 'Projected balance chart: from ${formatMoney(current)} '
                'to ${formatMoney(balances.last)} over $horizon months, '
                'target ${formatMoney(target)}',
            child: CustomPaint(
              key: const Key('chart'),
              size: Size.infinite,
              painter: BalanceChartPainter(
                balances: balances,
                target: target,
                lineColor: scheme.primary,
                targetColor: scheme.tertiary,
                gridColor: scheme.outlineVariant,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Now'),
              Text(months == null ? '5 years' : formatMonths(horizon)),
            ],
          ),
        ),
        Text('Dashed line = target', style: theme.textTheme.bodySmall),
        const SizedBox(height: 16),
        FilledButton.icon(
          key: const Key('save'),
          onPressed: () => _promptSave(SavedGoal(
            name: '',
            target: target,
            current: current,
            monthly: monthly,
            ratePct: rate,
            savedAt: DateTime.now(),
          )),
          icon: const Icon(Icons.bookmark_add_outlined),
          label: const Text('Save goal'),
        ),
      ]);
    }

    return ListView(padding: const EdgeInsets.all(16), children: children);
  }
}
