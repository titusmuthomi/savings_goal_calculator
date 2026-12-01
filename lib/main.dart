import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'home_page.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(SavingsApp(prefs: prefs));
}

class SavingsApp extends StatefulWidget {
  const SavingsApp({super.key, required this.prefs});

  final SharedPreferences prefs;

  @override
  State<SavingsApp> createState() => _SavingsAppState();
}

class _SavingsAppState extends State<SavingsApp> {
  late ThemeMode _mode = themeModeFromName(widget.prefs.getString(kThemeKey));

  void _cycleTheme() {
    final next = nextThemeMode(_mode);
    setState(() => _mode = next);
    widget.prefs.setString(kThemeKey, next.name);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Savings Goal',
      theme: buildTheme(Colors.green, Brightness.light),
      darkTheme: buildTheme(Colors.green, Brightness.dark),
      themeMode: _mode,
      home: HomeShell(
        prefs: widget.prefs,
        themeMode: _mode,
        onCycleTheme: _cycleTheme,
      ),
    );
  }
}
