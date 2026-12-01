import 'package:flutter/material.dart';

import 'goal.dart';

void main() => runApp(const SavingsApp());

class SavingsApp extends StatelessWidget {
  const SavingsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Savings Goal',
      theme: ThemeData(colorSchemeSeed: Colors.green, useMaterial3: true),
      home: const SavingsPage(),
    );
  }
}

class SavingsPage extends StatefulWidget {
  const SavingsPage({super.key});

  @override
  State<SavingsPage> createState() => _SavingsPageState();
}

class _SavingsPageState extends State<SavingsPage> {
  final _target = TextEditingController(text: '10000');
  final _current = TextEditingController(text: '2500');
  final _monthly = TextEditingController(text: '500');

  @override
  void dispose() {
    _target.dispose();
    _current.dispose();
    _monthly.dispose();
    super.dispose();
  }

  Widget _field(String label, TextEditingController c) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: c,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
          ),
          onChanged: (_) => setState(() {}),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final target = double.tryParse(_target.text);
    final current = double.tryParse(_current.text) ?? 0;
    final monthly = double.tryParse(_monthly.text) ?? 0;
    final valid = target != null && target > 0;

    String summary = 'Enter a target amount';
    double pct = 0;
    if (valid) {
      pct = progress(target, current);
      final months = monthsToGoal(target, current, monthly);
      summary = months == null
          ? 'Add a monthly contribution to reach your goal'
          : months == 0
              ? 'Goal reached!'
              : '$months months to goal';
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Savings Goal')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _field('Target amount', _target),
          _field('Current savings', _current),
          _field('Monthly contribution', _monthly),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: pct, minHeight: 12),
          const SizedBox(height: 8),
          Text('${(pct * 100).toStringAsFixed(1)}% saved'),
          const SizedBox(height: 16),
          Text(
            summary,
            key: const Key('summary'),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ],
      ),
    );
  }
}
