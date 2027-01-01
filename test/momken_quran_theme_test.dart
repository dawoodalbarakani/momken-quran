import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:momken_quran/theme/momken_quran_theme.dart';

void main() {
  group('MomkenQuranTheme', () {
    test('light theme uses the forest and warm parchment palette', () {
      final theme = MomkenQuranTheme.light();

      expect(theme.useMaterial3, isTrue);
      expect(theme.colorScheme.primary, MomkenQuranTheme.forest);
      expect(theme.colorScheme.surface, MomkenQuranTheme.parchment);
      expect(theme.scaffoldBackgroundColor, MomkenQuranTheme.parchment);
      expect(theme.cardTheme.elevation, 0);
      expect(theme.cardTheme.shape, isA<RoundedRectangleBorder>());
    });

    test('dark theme keeps warm charcoal surfaces and readable ink', () {
      final theme = MomkenQuranTheme.dark();

      expect(theme.brightness, Brightness.dark);
      expect(theme.colorScheme.primary, MomkenQuranTheme.mint);
      expect(theme.scaffoldBackgroundColor, MomkenQuranTheme.darkGreen);
      expect(theme.colorScheme.onSurface, MomkenQuranTheme.darkInk);
    });

    test('interactive controls use consistent accessible touch targets', () {
      for (final theme in [
        MomkenQuranTheme.light(),
        MomkenQuranTheme.dark(),
        MomkenQuranTheme.dark(oledBlack: true),
      ]) {
        expect(theme.filledButtonTheme.style?.minimumSize?.resolve({}), const Size(48, 48));
        expect(theme.outlinedButtonTheme.style?.minimumSize?.resolve({}), const Size(48, 48));
        expect(theme.iconButtonTheme.style?.minimumSize?.resolve({}), const Size(48, 48));
        expect(theme.sliderTheme.activeTrackColor, theme.colorScheme.primary);
        expect(theme.bottomSheetTheme.backgroundColor, theme.colorScheme.surface);
      }
    });

    test('OLED option changes dark surfaces to true black', () {
      final theme = MomkenQuranTheme.dark(oledBlack: true);

      expect(theme.scaffoldBackgroundColor, Colors.black);
      expect(theme.colorScheme.surface, Colors.black);
      expect(theme.cardTheme.color, const Color(0xFF080808));
    });
  });
}
