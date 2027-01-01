import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReaderPreferences {
  static const _themeModeKey = 'reader.themeMode';
  static const _oledBlackKey = 'reader.display.oledBlack';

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
}
