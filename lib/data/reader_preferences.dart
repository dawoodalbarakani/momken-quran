import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReaderPreferences {
  static const _themeModeKey = 'reader.themeMode';
  static const _oledBlackKey = 'reader.display.oledBlack';
  static const _warmthKey = 'reader.display.warmth';
  static const _dimKey = 'reader.display.dim';

  static Future<ThemeMode> loadThemeMode() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      return switch (preferences.getString(_themeModeKey)) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        'system' || null => ThemeMode.system,
        _ => ThemeMode.system,
      };
    } catch (_) {
      return ThemeMode.system;
    }
  }

  static Future<void> saveThemeMode(ThemeMode mode) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final value = switch (mode) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
      };
      await preferences.setString(_themeModeKey, value);
    } catch (_) {
      // Keep the in-memory setting usable if platform storage is unavailable.
    }
  }
  static Future<bool> loadOledBlack() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      return preferences.getBool(_oledBlackKey) ?? false;
    } catch (_) { return false; }
  }

  static Future<void> saveOledBlack(bool enabled) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setBool(_oledBlackKey, enabled);
    } catch (_) { /* In-memory setting remains available. */ }
  }
  static Future<double> loadWarmth() => _loadLevel(_warmthKey);
  static Future<double> loadDim() => _loadLevel(_dimKey);

  static Future<double> _loadLevel(String key) async {
    try {
      final value = (await SharedPreferences.getInstance()).getDouble(key) ?? 0;
      return value.clamp(0.0, 1.0);
    } catch (_) { return 0; }
  }

  static Future<void> saveWarmth(double value) => _saveLevel(_warmthKey, value);
  static Future<void> saveDim(double value) => _saveLevel(_dimKey, value);

  static Future<void> _saveLevel(String key, double value) async {
    try {
      await (await SharedPreferences.getInstance()).setDouble(key, value.clamp(0.0, 1.0));
    } catch (_) { /* In-memory setting remains available. */ }
  }
}
