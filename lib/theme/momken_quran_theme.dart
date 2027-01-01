import 'package:flutter/material.dart';

/// Shared semantic Material 3 themes for the Momken Quran application.
///
/// The Mushaf page itself is rendered by Quran Engine/QVP and is deliberately
/// not recolored by these application chrome tokens.
abstract final class MomkenQuranTheme {
  // Light palette: quiet forest, warm parchment and deep botanical ink.
  static const forest = Color(0xFF176B45);
  static const forestDeep = Color(0xFF105537);
  static const forestSoft = Color(0xFFE2EEE6);
  static const parchment = Color(0xFFFAF6EE);
  static const parchmentSurface = Color(0xFFFFFCF6);
  static const parchmentLow = Color(0xFFF2EDE4);
  static const ink = Color(0xFF24201B);
  static const mutedInk = Color(0xFF8B7B65);
  static const border = Color(0xFFD9CBB4);

  // Dark palette: warm charcoal surfaces with a light mint accent.
  static const darkGreen = Color(0xFF1F221E);
  static const darkSurface = Color(0xFF2A2E29);
  static const darkSurfaceLow = Color(0xFF20231F);
  static const darkInk = Color(0xFFECE7DC);
  static const darkMutedInk = Color(0xFFB8B1A2);
  static const mint = Color(0xFF7FD1A6);
  static const mintContainer = Color(0xFF174832);
  static const darkBorder = Color(0xFF3A4039);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: forest,
      brightness: Brightness.light,
    ).copyWith(
      primary: forest,
      onPrimary: Colors.white,
      primaryContainer: forestSoft,
      onPrimaryContainer: forestDeep,
      secondary: mutedInk,
      onSecondary: Colors.white,
      surface: parchment,
      onSurface: ink,
      surfaceContainerLowest: parchmentSurface,
      surfaceContainerLow: parchmentLow,
      surfaceContainer: const Color(0xFFF6F1E8),
      surfaceContainerHigh: const Color(0xFFEEE7D9),
      surfaceContainerHighest: const Color(0xFFE6DFD3),
      onSurfaceVariant: mutedInk,
      outline: const Color(0xFF8B7B65),
      outlineVariant: border,
      shadow: const Color(0xFF24201B),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: parchment,
      appBarTheme: const AppBarTheme(
        backgroundColor: parchment,
        foregroundColor: ink,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: parchmentSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: border),
        ),
      ),
      dividerTheme: const DividerThemeData(color: border, thickness: 1),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: const Size(48, 48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), side: BorderSide(color: scheme.outlineVariant)),
      ),
      iconButtonTheme: IconButtonThemeData(style: IconButton.styleFrom(minimumSize: const Size(48, 48))),
      sliderTheme: SliderThemeData(
        activeTrackColor: scheme.primary,
        inactiveTrackColor: scheme.surfaceContainerHighest,
        thumbColor: scheme.primary,
        overlayColor: scheme.primary.withValues(alpha: .12),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        modalBackgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }

  static ThemeData dark({bool oledBlack = false}) {
    final background = oledBlack ? Colors.black : darkGreen;
    final surface = oledBlack ? const Color(0xFF080808) : darkSurface;
    final surfaceLow = oledBlack ? const Color(0xFF050505) : darkSurfaceLow;
    final outline = oledBlack ? const Color(0xFF292929) : darkBorder;

    final scheme = ColorScheme.fromSeed(
      seedColor: mint,
      brightness: Brightness.dark,
    ).copyWith(
      primary: mint,
      onPrimary: const Color(0xFF1B2819),
      primaryContainer: mintContainer,
      onPrimaryContainer: const Color(0xFFD7F3E2),
      secondary: darkMutedInk,
      onSecondary: const Color(0xFF20231F),
      surface: background,
      onSurface: darkInk,
      surfaceContainerLowest: background,
      surfaceContainerLow: surfaceLow,
      surfaceContainer: surface,
      surfaceContainerHigh: oledBlack ? const Color(0xFF101010) : const Color(0xFF2A2E29),
      surfaceContainerHighest: oledBlack ? const Color(0xFF181818) : const Color(0xFF343A34),
      onSurfaceVariant: darkMutedInk,
      outline: oledBlack ? const Color(0xFF686868) : const Color(0xFF8B9188),
      outlineVariant: outline,
      shadow: Colors.black,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: darkInk,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: outline),
        ),
      ),
      dividerTheme: DividerThemeData(color: outline, thickness: 1),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: const Size(48, 48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), side: BorderSide(color: scheme.outlineVariant)),
      ),
      iconButtonTheme: IconButtonThemeData(style: IconButton.styleFrom(minimumSize: const Size(48, 48))),
      sliderTheme: SliderThemeData(
        activeTrackColor: scheme.primary,
        inactiveTrackColor: scheme.surfaceContainerHighest,
        thumbColor: scheme.primary,
        overlayColor: scheme.primary.withValues(alpha: .12),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        modalBackgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }
}
