import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'calculator_page.dart';
import 'goals_page.dart';
import 'saved_goal.dart';
import 'store.dart';
import 'theme.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.prefs,
    required this.themeMode,
    required this.onCycleTheme,
  });

  final SharedPreferences prefs;
  final ThemeMode themeMode;
  final VoidCallback onCycleTheme;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late final ListStore<SavedGoal> _store = ListStore(
    prefs: widget.prefs,
    key: 'goals',
    fromJson: SavedGoal.fromJson,
    toJson: (g) => g.toJson(),
  );
  late List<SavedGoal> _goals = _store.load();
  int _tab = 0;
  int _seq = 0;
  SavedGoal? _opened;

  /// Saving under an existing name replaces that goal.
  void _add(SavedGoal g) {
    setState(() {
      _goals = [
        g,
        for (final x in _goals)
          if (x.name.toLowerCase() != g.name.toLowerCase()) x,
      ];
      _opened = g;
    });
    _store.save(_goals);
  }

  void _delete(int i) {
    setState(() => _goals = [..._goals]..removeAt(i));
    _store.save(_goals);
  }

  void _open(SavedGoal g) => setState(() {
        _opened = g;
        _seq++;
        _tab = 0;
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_tab == 0 ? 'Savings Goal' : 'Saved Goals'),
        actions: [
          ThemeToggleButton(
              mode: widget.themeMode, onPressed: widget.onCycleTheme),
        ],
      ),
      body: IndexedStack(
        index: _tab,
        children: [
          CalculatorPage(
            key: ValueKey(_seq),
            initial: _opened,
            onSave: _add,
          ),
          GoalsPage(goals: _goals, onOpen: _open, onDelete: _delete),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
            key: Key('nav-calc'),
            icon: Icon(Icons.savings_outlined),
            label: 'Plan',
          ),
          NavigationDestination(
            key: Key('nav-goals'),
            icon: Icon(Icons.flag_outlined),
            label: 'Goals',
          ),
        ],
      ),
    );
  }
}
