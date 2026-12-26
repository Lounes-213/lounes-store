import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class StorePalette extends ThemeExtension<StorePalette> {
  const StorePalette({
    required this.isDark,
    required this.bg,
    required this.surface,
    required this.surfaceAlt,
    required this.ink,
    required this.inkMuted,
    required this.border,
    required this.shadow,
    required this.accent,
    required this.accentInk,
    required this.green,
    required this.greenInk,
    required this.yellow,
    required this.yellowInk,
    required this.danger,
  });

  final bool isDark;
  final Color bg;
  final Color surface;
  final Color surfaceAlt;
  final Color ink;
  final Color inkMuted;
  final Color border;
  final Color shadow;
  final Color accent;
  final Color accentInk;
  final Color green;
  final Color greenInk;
  final Color yellow;
  final Color yellowInk;
  final Color danger;

  static const light = StorePalette(
    isDark: false,
    bg: Color(0xFFF6F7FB),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFECEFF7),
    ink: Color(0xFF0A0E17),
    inkMuted: Color(0xFF545F73),
    border: Color(0xFF0A0E17),
    shadow: Color(0xFF0A0E17),
    accent: Color(0xFF2553F5),
    accentInk: Color(0xFFFFFFFF),
    green: Color(0xFF15B067),
    greenInk: Color(0xFF031F11),
    yellow: Color(0xFFFFD81A),
    yellowInk: Color(0xFF0A0E17),
    danger: Color(0xFFE5383B),
  );

  static const dark = StorePalette(
    isDark: true,
    bg: Color(0xFF0B0F1A),
    surface: Color(0xFF131A2C),
    surfaceAlt: Color(0xFF1C263E),
    ink: Color(0xFFF4F6FB),
    inkMuted: Color(0xFF93A1BD),
    border: Color(0xFF394B72),
    shadow: Color(0xFF020409),
    accent: Color(0xFF4F7CFF),
    accentInk: Color(0xFFFFFFFF),
    green: Color(0xFF27C97E),
    greenInk: Color(0xFF042113),
    yellow: Color(0xFFF7BC1E),
    yellowInk: Color(0xFF0A0E17),
    danger: Color(0xFFFF5A5F),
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
          : GoogleFonts.spaceGrotesk(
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
      ),
      extensions: [p],
      textTheme: TextTheme(
        displayLarge: base(28, FontWeight.w800),
        headlineMedium: base(21, FontWeight.w800),
        titleLarge: base(17, FontWeight.w700),
        titleMedium: base(14.5, FontWeight.w700),
        bodyMedium: base(13, FontWeight.w500, color: p.inkMuted),
        labelLarge: base(12.5, FontWeight.w800),
        labelSmall: base(10.5, FontWeight.w700),
      ),
    );
  }
}
