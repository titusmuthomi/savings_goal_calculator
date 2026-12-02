import 'package:flutter/material.dart';

/// SharedPreferences key for the chosen theme mode.
const String kThemeKey = 'theme_mode';

ThemeMode themeModeFromName(String? name) => ThemeMode.values.firstWhere(
      (m) => m.name == name,
      orElse: () => ThemeMode.system,
    );

/// Cycles system -> light -> dark -> system.
ThemeMode nextThemeMode(ThemeMode mode) => switch (mode) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    };

ThemeData buildTheme(Color seed, Brightness brightness) => ThemeData(
      colorSchemeSeed: seed,
      brightness: brightness,
      useMaterial3: true,
    );

/// Border used by every text field so they look consistent.
const InputBorder kFieldBorder = OutlineInputBorder();

/// Formats a timestamp as `YYYY-MM-DD HH:mm`.
String formatTimestamp(DateTime t) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${t.year}-${two(t.month)}-${two(t.day)} ${two(t.hour)}:${two(t.minute)}';
}

class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({
    super.key,
    required this.mode,
    required this.onPressed,
  });

  final ThemeMode mode;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final icon = switch (mode) {
      ThemeMode.system => Icons.brightness_auto,
      ThemeMode.light => Icons.light_mode,
      ThemeMode.dark => Icons.dark_mode,
    };
    return IconButton(
      key: const Key('theme'),
      tooltip: 'Theme: ${mode.name} (tap to change)',
      icon: Icon(icon),
      onPressed: onPressed,
    );
  }
}
