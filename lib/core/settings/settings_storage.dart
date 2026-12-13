import 'package:shared_preferences/shared_preferences.dart';

/// Minimal key/value abstraction so settings logic is unit-testable.
abstract interface class SettingsStorage {
  Future<String?> read(String key);

  Future<void> write(String key, String value);
}

/// Production storage backed by SharedPreferences.
class SharedPreferencesStorage implements SettingsStorage {
  @override
  Future<String?> read(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(key);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(String key, String value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, value);
    } catch (_) {
      // Settings still work in-memory when a platform store is unavailable.
    }
  }
}

/// In-memory storage for tests and previews.
class InMemorySettingsStorage implements SettingsStorage {
  final Map<String, String> _values;

  InMemorySettingsStorage([Map<String, String>? seed])
    : _values = Map<String, String>.from(seed ?? const {});

  Map<String, String> get values => Map.unmodifiable(_values);

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async => _values[key] = value;
}
