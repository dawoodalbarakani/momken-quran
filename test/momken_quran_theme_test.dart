import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:momken_quran/theme/momken_quran_theme.dart';

void main() {
  group('MomkenQuranTheme', () {
    test('light theme uses the olive and warm ivory palette', () {
      final theme = MomkenQuranTheme.light();

      expect(theme.useMaterial3, isTrue);
      expect(theme.colorScheme.primary, MomkenQuranTheme.olive);
      expect(theme.colorScheme.surface, MomkenQuranTheme.ivory);
      expect(theme.scaffoldBackgroundColor, MomkenQuranTheme.ivory);
      expect(theme.cardTheme.elevation, 0);
      expect(theme.cardTheme.shape, isA<RoundedRectangleBorder>());
    });

    test('dark theme keeps deep green surfaces and readable ink', () {
      final theme = MomkenQuranTheme.dark();

      expect(theme.brightness, Brightness.dark);
      expect(theme.colorScheme.primary, MomkenQuranTheme.darkOlive);
      expect(theme.scaffoldBackgroundColor, MomkenQuranTheme.darkGreen);
      expect(theme.colorScheme.onSurface, MomkenQuranTheme.darkInk);
    });

    test('OLED option changes dark surfaces to true black', () {
      final theme = MomkenQuranTheme.dark(oledBlack: true);

      expect(theme.scaffoldBackgroundColor, Colors.black);
      expect(theme.colorScheme.surface, Colors.black);
      expect(theme.cardTheme.color, const Color(0xFF080808));
    });
  });
}
