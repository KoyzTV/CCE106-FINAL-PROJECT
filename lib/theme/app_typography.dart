import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTypography {
  AppTypography._();

  static bool useSystemFontFallback = false;

  static TextStyle _inter({
    required double size,
    required FontWeight weight,
    required double lineHeight,
    double? letterSpacing,
  }) {
    final base = TextStyle(
      fontSize: size,
      fontWeight: weight,
      height: lineHeight / size,
      letterSpacing: letterSpacing,
    );

    if (useSystemFontFallback) return base;
    return GoogleFonts.inter(textStyle: base);
  }

  static TextStyle get displayLarge => _inter(
        size: 36,
        weight: FontWeight.w800,
        lineHeight: 44,
        letterSpacing: -0.6,
      );

  static TextStyle get displayMedium => _inter(
        size: 30,
        weight: FontWeight.w700,
        lineHeight: 38,
        letterSpacing: -0.4,
      );

  static TextStyle get displaySmall => _inter(
        size: 26,
        weight: FontWeight.w700,
        lineHeight: 34,
        letterSpacing: -0.3,
      );

  // ── Headline ──
  static TextStyle get headlineLarge => _inter(
        size: 24,
        weight: FontWeight.w700,
        lineHeight: 32,
        letterSpacing: -0.2,
      );

  static TextStyle get headlineMedium => _inter(
        size: 22,
        weight: FontWeight.w600,
        lineHeight: 30,
        letterSpacing: -0.15,
      );

  static TextStyle get headlineSmall => _inter(
        size: 20,
        weight: FontWeight.w600,
        lineHeight: 28,
      );
  static TextStyle get headlineMediumMobile => _inter(
        size: 20,
        weight: FontWeight.w700,
        lineHeight: 28,
        letterSpacing: -0.15,
      );

  static TextStyle get headlineSmallMobile => _inter(
        size: 18,
        weight: FontWeight.w600,
        lineHeight: 24,
      );

  static TextStyle get titleLarge => _inter(
        size: 18,
        weight: FontWeight.w600,
        lineHeight: 26,
      );

  static TextStyle get titleMedium => _inter(
        size: 16,
        weight: FontWeight.w600,
        lineHeight: 24,
        letterSpacing: 0.1,
      );

  static TextStyle get titleSmall => _inter(
        size: 14,
        weight: FontWeight.w600,
        lineHeight: 20,
        letterSpacing: 0.1,
      );

  static TextStyle get subtitle => _inter(
        size: 15,
        weight: FontWeight.w500,
        lineHeight: 22,
      );
  static TextStyle get bodyLarge => _inter(
        size: 16,
        weight: FontWeight.w400,
        lineHeight: 24,
      );

  static TextStyle get bodyMedium => _inter(
        size: 14,
        weight: FontWeight.w400,
        lineHeight: 20,
      );

  static TextStyle get bodySmall => _inter(
        size: 13,
        weight: FontWeight.w400,
        lineHeight: 18,
      );
  static TextStyle get labelLarge => _inter(
        size: 14,
        weight: FontWeight.w600,
        lineHeight: 20,
        letterSpacing: 0.1,
      );

  static TextStyle get labelMedium => _inter(
        size: 12,
        weight: FontWeight.w500,
        lineHeight: 16,
        letterSpacing: 0.4,
      );

  static TextStyle get labelSmall => _inter(
        size: 11,
        weight: FontWeight.w500,
        lineHeight: 14,
        letterSpacing: 0.4,
      );

  static TextStyle get caption => _inter(
        size: 12,
        weight: FontWeight.w400,
        lineHeight: 16,
        letterSpacing: 0.3,
      );

  static TextStyle get button => _inter(
        size: 15,
        weight: FontWeight.w600,
        lineHeight: 20,
        letterSpacing: 0.1,
      );

  static TextStyle get numeric => _inter(
        size: 15,
        weight: FontWeight.w600,
        lineHeight: 20,
      ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

  static TextTheme get textTheme => TextTheme(
        displayLarge: displayLarge,
        displayMedium: displayMedium,
        displaySmall: displaySmall,
        headlineLarge: headlineLarge,
        headlineMedium: headlineMedium,
        headlineSmall: headlineSmall,
        titleLarge: titleLarge,
        titleMedium: titleMedium,
        titleSmall: titleSmall,
        bodyLarge: bodyLarge,
        bodyMedium: bodyMedium,
        bodySmall: bodySmall,
        labelLarge: labelLarge,
        labelMedium: labelMedium,
        labelSmall: labelSmall,
      );
}
