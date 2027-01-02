import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

@immutable
class QvpReaderSettings {
  const QvpReaderSettings({
    this.lineSpacing = 1, this.padSide = 0, this.maxAspectSlack = 0,
    this.fillHeight = true, this.surahHeaderFrames = true, this.panZoomEnabled = true,
    this.maxZoom = 12, this.hitMaxDistance = 6, this.paperShadow = false,
    this.zoomMode = 'stepped', this.tajweedEnabled = true,
    this.pageAppearance = 'auto',
  });
  final double lineSpacing, padSide, maxAspectSlack, maxZoom, hitMaxDistance;
  final bool fillHeight, surahHeaderFrames, panZoomEnabled, paperShadow, tajweedEnabled;
  final String zoomMode, pageAppearance;
  QvpReaderSettings copyWith({
    double? lineSpacing, double? padSide, double? maxAspectSlack,
    bool? fillHeight, bool? surahHeaderFrames, bool? panZoomEnabled,
    double? maxZoom, double? hitMaxDistance, bool? paperShadow,
    String? zoomMode, bool? tajweedEnabled, String? pageAppearance,
  }) => QvpReaderSettings(
    lineSpacing: lineSpacing ?? this.lineSpacing, padSide: padSide ?? this.padSide,
    maxAspectSlack: maxAspectSlack ?? this.maxAspectSlack, fillHeight: fillHeight ?? this.fillHeight,
    surahHeaderFrames: surahHeaderFrames ?? this.surahHeaderFrames,
    panZoomEnabled: panZoomEnabled ?? this.panZoomEnabled, maxZoom: maxZoom ?? this.maxZoom,
    hitMaxDistance: hitMaxDistance ?? this.hitMaxDistance, paperShadow: paperShadow ?? this.paperShadow,
    zoomMode: zoomMode ?? this.zoomMode, tajweedEnabled: tajweedEnabled ?? this.tajweedEnabled,
    pageAppearance: pageAppearance ?? this.pageAppearance,
  );
  Map<String, Object> toMap() => {
    'lineSpacing': lineSpacing, 'padSide': padSide, 'maxAspectSlack': maxAspectSlack,
    'fillHeight': fillHeight, 'surahHeaderFrames': surahHeaderFrames,
    'panZoomEnabled': panZoomEnabled, 'maxZoom': maxZoom, 'hitMaxDistance': hitMaxDistance,
    'paperShadow': paperShadow, 'zoomMode': zoomMode, 'tajweedEnabled': tajweedEnabled,
    'pageAppearance': pageAppearance,
  };
  factory QvpReaderSettings.fromMap(Map<String, Object?> map) {
    double number(String key, double fallback, double min, double max) {
      final value = map[key];
      return (value is num ? value.toDouble() : fallback).clamp(min, max).toDouble();
    }
    bool flag(String key, bool fallback) => map[key] is bool ? map[key] as bool : fallback;
    final mode = map['zoomMode'];
    return QvpReaderSettings(
      lineSpacing: number('lineSpacing', 1, 1, 1.5),
      padSide: number('padSide', 0, 0, 48),
      maxAspectSlack: number('maxAspectSlack', 0, 0, 1.5),
      fillHeight: flag('fillHeight', true), surahHeaderFrames: flag('surahHeaderFrames', true),
      panZoomEnabled: flag('panZoomEnabled', true), maxZoom: number('maxZoom', 12, 1, 12),
      hitMaxDistance: number('hitMaxDistance', 6, 0, 12), paperShadow: flag('paperShadow', false),
      zoomMode: mode is String && const {'stepped', 'continuous', 'magnify'}.contains(mode) ? mode : 'stepped',
      tajweedEnabled: flag('tajweedEnabled', true),
      pageAppearance: map['pageAppearance'] is String &&
              const {'auto', 'light', 'dark', 'paper'}.contains(map['pageAppearance'])
          ? map['pageAppearance'] as String
          : 'auto',
    );
  }
}

class ReaderPreferences {
  static const _themeModeKey = 'reader.themeMode';
  static const _oledBlackKey = 'reader.display.oledBlack';
  static const _warmthKey = 'reader.display.warmth';
  static const _dimKey = 'reader.display.dim';
  static const _qvpSettingsKey = 'reader.qvp.settings';
  static const _surahHeaderFramesMigrationKey = 'reader.qvp.surahHeaderFramesActivated.v1';

  static Future<QvpReaderSettings> loadQvpSettings() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final raw = preferences.getString(_qvpSettingsKey);
      final decoded = raw == null ? null : jsonDecode(raw);
      final settings = decoded is Map<String, dynamic>
          ? QvpReaderSettings.fromMap(decoded)
          : const QvpReaderSettings();
      // Enable the original surah-name ornaments once for existing installs.
      // After this migration, the user's in-app switch remains authoritative.
      if (!(preferences.getBool(_surahHeaderFramesMigrationKey) ?? false)) {
        final activated = settings.copyWith(surahHeaderFrames: true);
        await preferences.setString(_qvpSettingsKey, jsonEncode(activated.toMap()));
        await preferences.setBool(_surahHeaderFramesMigrationKey, true);
        return activated;
      }
      return settings;
    } catch (_) {
      // Invalid or unavailable settings fall back to QVP defaults.
    }
    return const QvpReaderSettings();
  }
  static Future<void> saveQvpSettings(QvpReaderSettings settings) async {
    try {
      await (await SharedPreferences.getInstance()).setString(_qvpSettingsKey, jsonEncode(settings.toMap()));
    } catch (_) {
      // Keep the in-memory setting usable if storage is unavailable.
    }
  }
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
