import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Google Play Store Material 3 inspired palette (Light & Dark).
class StorePalette extends ThemeExtension<StorePalette> {
  const StorePalette({
    required this.isDark,
    required this.bg,
    required this.surface,
    required this.surfaceAlt,
    required this.searchBg,
    required this.ink,
    required this.inkMuted,
    required this.divider,
    required this.accent,
    required this.accentSoft,
    required this.accentInk,
    required this.blue,
    required this.danger,
  });

  final bool isDark;
  final Color bg;
  final Color surface;
  final Color surfaceAlt;
  final Color searchBg;
  final Color ink;
  final Color inkMuted;
  final Color divider;
  final Color accent; // Google Play Emerald Green #01875F
  final Color accentSoft;
  final Color accentInk;
  final Color blue;
  final Color danger;

  static const light = StorePalette(
    isDark: false,
    bg: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFF1F3F4),
    searchBg: Color(0xFFF0F4F9),
    ink: Color(0xFF202124),
    inkMuted: Color(0xFF5F6368),
    divider: Color(0xFFE8EAED),
    accent: Color(0xFF01875F),
    accentSoft: Color(0xFFE6F4EA),
    accentInk: Color(0xFFFFFFFF),
    blue: Color(0xFF0B57D0),
    danger: Color(0xFFD93025),
  );

  static const dark = StorePalette(
    isDark: true,
    bg: Color(0xFF131314),
    surface: Color(0xFF1E1F20),
    surfaceAlt: Color(0xFF282A2C),
    searchBg: Color(0xFF282A2C),
    ink: Color(0xFFE3E3E3),
    inkMuted: Color(0xFF9AA0A6),
    divider: Color(0xFF333537),
    accent: Color(0xFF34A853),
    accentSoft: Color(0xFF173623),
    accentInk: Color(0xFF041F0E),
    blue: Color(0xFFA8C7FA),
    danger: Color(0xFFF28B82),
  );

  static StorePalette of(BuildContext context) =>
      Theme.of(context).extension<StorePalette>() ?? light;

  @override
  StorePalette copyWith({bool? isDark}) => this;

  @override
  StorePalette lerp(ThemeExtension<StorePalette>? other, double t) => this;
}

class StoreTheme {
  static ThemeData build({required bool dark, required String langCode}) {
    final p = dark ? StorePalette.dark : StorePalette.light;
    final isAr = langCode == 'ar';
    TextStyle base(double size, FontWeight weight, {Color? color}) {
      return isAr
          ? GoogleFonts.tajawal(
              fontSize: size,
              fontWeight: weight,
              color: color ?? p.ink,
            )
          : GoogleFonts.inter(
              fontSize: size,
              fontWeight: weight,
              color: color ?? p.ink,
            );
    }

    return ThemeData(
      useMaterial3: true,
      brightness: dark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: p.bg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: p.accent,
        brightness: dark ? Brightness.dark : Brightness.light,
        surface: p.surface,
      ),
      dividerColor: p.divider,
      extensions: [p],
      textTheme: TextTheme(
        displayLarge: base(24, FontWeight.w700),
        headlineMedium: base(20, FontWeight.w600),
        titleLarge: base(17, FontWeight.w600),
        titleMedium: base(14.5, FontWeight.w500),
        bodyMedium: base(13.5, FontWeight.w400, color: p.inkMuted),
        labelLarge: base(13.5, FontWeight.w600),
        labelSmall: base(11.5, FontWeight.w500, color: p.inkMuted),
      ),
    );
  }
}
