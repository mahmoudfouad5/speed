import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  const AppTheme._();

  static final ThemeData darkTheme = _theme(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF08101D),
    surface: const Color(0xFF111C2E),
    primary: const Color(0xFF2563EB),
    secondary: const Color(0xFFF97316),
    cardTint: const Color(0xFFF8FAFC),
  );

  static final ThemeData lightTheme = _theme(
    brightness: Brightness.light,
    scaffoldBackgroundColor: const Color(0xFFEFF6FF),
    surface: const Color(0xFFFFFFFF),
    primary: const Color(0xFF2563EB),
    secondary: const Color(0xFFF97316),
    cardTint: const Color(0xFF0F172A),
  );

  static ThemeData _theme({
    required Brightness brightness,
    required Color scaffoldBackgroundColor,
    required Color surface,
    required Color primary,
    required Color secondary,
    required Color cardTint,
  }) {
    final base = ThemeData(brightness: brightness);
    final colorScheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: brightness,
      primary: primary,
      secondary: secondary,
      surface: surface,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: scaffoldBackgroundColor,
      colorScheme: colorScheme,
      textTheme: GoogleFonts.firaSansTextTheme(base.textTheme).apply(
        bodyColor: brightness == Brightness.dark
            ? const Color(0xFFF8FAFC)
            : const Color(0xFF0F172A),
        displayColor: brightness == Brightness.dark
            ? const Color(0xFFF8FAFC)
            : const Color(0xFF0F172A),
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      dividerColor: colorScheme.outlineVariant.withValues(alpha: 0.35),
      cardTheme: CardThemeData(
        color: cardTint.withValues(
          alpha: brightness == Brightness.dark ? 0.08 : 0.03,
        ),
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: GoogleFonts.firaSans(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          side: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.7),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: GoogleFonts.firaSans(fontWeight: FontWeight.w700),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          padding: WidgetStateProperty.all(
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          ),
          side: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return BorderSide(color: primary, width: 1.4);
            }
            return BorderSide(
              color: colorScheme.outlineVariant.withValues(alpha: 0.55),
            );
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return brightness == Brightness.dark
                  ? Colors.white
                  : const Color(0xFF0F172A);
            }
            return colorScheme.onSurface.withValues(alpha: 0.82);
          }),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return primary.withValues(
                alpha: brightness == Brightness.dark ? 0.28 : 0.14,
              );
            }
            return surface.withValues(
              alpha: brightness == Brightness.dark ? 0.44 : 0.9,
            );
          }),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return primary;
          }
          return colorScheme.outline;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return primary.withValues(alpha: 0.35);
          }
          return colorScheme.outlineVariant.withValues(alpha: 0.35);
        }),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }
}
