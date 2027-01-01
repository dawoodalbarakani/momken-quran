import 'package:flutter/material.dart';

/// Shared semantic Material 3 themes for the Momken Quran application.
///
/// The Mushaf page itself is rendered by Quran Engine/QVP and is deliberately
/// not recolored by these application chrome tokens.
abstract final class MomkenQuranTheme {
  // Light palette: quiet olive, warm ivory and deep botanical ink.
  static const olive = Color(0xFF66734F);
  static const oliveDeep = Color(0xFF46543A);
  static const oliveSoft = Color(0xFFE7EBDD);
  static const ivory = Color(0xFFF7F5F0);
  static const ivorySurface = Color(0xFFFFFEFA);
  static const ivoryLow = Color(0xFFF0EDE4);
  static const ink = Color(0xFF263528);
  static const mutedInk = Color(0xFF5F685B);
  static const border = Color(0xFFD3CEC4);

  // Dark palette: deep Madinah green with restrained, low-chroma highlights.
  static const darkGreen = Color(0xFF171C18);
  static const darkSurface = Color(0xFF222A23);
  static const darkSurfaceLow = Color(0xFF1D241E);
  static const darkInk = Color(0xFFE8E8DF);
  static const darkMutedInk = Color(0xFFB9C1B5);
  static const darkOlive = Color(0xFFA9B995);
  static const darkOliveContainer = Color(0xFF354332);
  static const darkBorder = Color(0xFF3B463C);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: olive,
      brightness: Brightness.light,
    ).copyWith(
      primary: olive,
      onPrimary: Colors.white,
      primaryContainer: oliveSoft,
      onPrimaryContainer: oliveDeep,
      secondary: mutedInk,
      onSecondary: Colors.white,
      surface: ivory,
      onSurface: ink,
      surfaceContainerLowest: ivorySurface,
      surfaceContainerLow: ivoryLow,
      surfaceContainer: const Color(0xFFF4F1E9),
      surfaceContainerHigh: const Color(0xFFECE9E0),
      surfaceContainerHighest: const Color(0xFFE5E2D9),
      onSurfaceVariant: mutedInk,
      outline: const Color(0xFF858477),
      outlineVariant: border,
      shadow: const Color(0xFF20251D),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: ivory,
      appBarTheme: const AppBarTheme(
        backgroundColor: ivory,
        foregroundColor: ink,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: ivorySurface,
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
      seedColor: darkOlive,
      brightness: Brightness.dark,
    ).copyWith(
      primary: darkOlive,
      onPrimary: const Color(0xFF1B2819),
      primaryContainer: darkOliveContainer,
      onPrimaryContainer: const Color(0xFFE1EAD9),
      secondary: darkMutedInk,
      onSecondary: const Color(0xFF202820),
      surface: background,
      onSurface: darkInk,
      surfaceContainerLowest: background,
      surfaceContainerLow: surfaceLow,
      surfaceContainer: surface,
      surfaceContainerHigh: oledBlack ? const Color(0xFF101010) : const Color(0xFF283129),
      surfaceContainerHighest: oledBlack ? const Color(0xFF181818) : const Color(0xFF303A31),
      onSurfaceVariant: darkMutedInk,
      outline: oledBlack ? const Color(0xFF686868) : const Color(0xFF7B8678),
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
