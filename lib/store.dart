import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Persists a list of JSON-serialisable items (newest first) in
/// SharedPreferences. Corrupt data is ignored instead of crashing the app.
class ListStore<T> {
  ListStore({
    required this.prefs,
    required this.key,
    required this.fromJson,
    required this.toJson,
    this.maxItems = 50,
  });

  final SharedPreferences prefs;
  final String key;
  final T Function(Map<String, dynamic> json) fromJson;
  final Map<String, dynamic> Function(T item) toJson;
  final int maxItems;

  List<T> load() {
    final raw = prefs.getString(key);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return [for (final e in list) fromJson(e as Map<String, dynamic>)];
    } catch (_) {
      return [];
    }
  }

  Future<void> save(List<T> items) async {
    final trimmed =
        items.length > maxItems ? items.sublist(0, maxItems) : items;
    await prefs.setString(key, jsonEncode([for (final e in trimmed) toJson(e)]));
  }
}
