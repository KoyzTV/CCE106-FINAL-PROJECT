import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ── Primary ──
  static const Color primary = Color(0xFF4D41DF);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFF675DF9);
  static const Color onPrimaryContainer = Color(0xFFFFFBFF);
  static const Color inversePrimary = Color(0xFFC4C0FF);
  static const Color primaryFixed = Color(0xFFE3DFFF);
  static const Color primaryFixedDim = Color(0xFFC4C0FF);
  static const Color onPrimaryFixed = Color(0xFF100069);
  static const Color onPrimaryFixedVariant = Color(0xFF3622CA);

  // ── Secondary ──
  static const Color secondary = Color(0xFF554FBD);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFF908BFD);
  static const Color onSecondaryContainer = Color(0xFF25188E);
  static const Color secondaryFixed = Color(0xFFE3DFFF);
  static const Color secondaryFixedDim = Color(0xFFC4C0FF);
  static const Color onSecondaryFixed = Color(0xFF110068);
  static const Color onSecondaryFixedVariant = Color(0xFF3D35A4);

  // ── Tertiary ──
  static const Color tertiary = Color(0xFF4A41E1);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFF645EFB);
  static const Color onTertiaryContainer = Color(0xFFFFFBFF);
  static const Color tertiaryFixed = Color(0xFFE2DFFF);
  static const Color tertiaryFixedDim = Color(0xFFC3C1FF);
  static const Color onTertiaryFixed = Color(0xFF0E006A);
  static const Color onTertiaryFixedVariant = Color(0xFF3223CC);

  // ── Error ──
  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);

  // ── Surface & Background ──
  static const Color surface = Color(0xFFF7F9FC);
  static const Color surfaceDim = Color(0xFFD8DADD);
  static const Color surfaceBright = Color(0xFFF7F9FC);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF2F4F7);
  static const Color surfaceContainer = Color(0xFFECEEF1);
  static const Color surfaceContainerHigh = Color(0xFFE6E8EB);
  static const Color surfaceContainerHighest = Color(0xFFE0E3E6);
  static const Color onSurface = Color(0xFF191C1E);
  static const Color onSurfaceVariant = Color(0xFF464555);
  static const Color surfaceVariant = Color(0xFFE0E3E6);
  static const Color inverseSurface = Color(0xFF2D3133);
  static const Color inverseOnSurface = Color(0xFFEFF1F4);
  static const Color surfaceTint = Color(0xFF4F44E2);
  static const Color background = Color(0xFFF7F9FC);
  static const Color onBackground = Color(0xFF191C1E);

  // ── Outline ──
  static const Color outline = Color(0xFF777587);
  static const Color outlineVariant = Color(0xFFC7C4D8);

  // ── Semantic extras ──
  static const Color success = Color(0xFF00875A);
  static const Color successContainer = Color(0xFFE3FCEF);
  static const Color onSuccess = Color(0xFFFFFFFF);

  static const Color warning = Color(0xFFB25E00);
  static const Color warningContainer = Color(0xFFFFF1DC);
  static const Color onWarning = Color(0xFFFFFFFF);

  static const Color info = Color(0xFF0B63CE);
  static const Color infoContainer = Color(0xFFE1EEFF);
  static const Color onInfo = Color(0xFFFFFFFF);

  // ── Interaction states ──
  static const Color hover = Color(0x0F4D41DF); // 6% primary
  static const Color selected = Color(0x1F4D41DF); // 12% primary
  static const Color focus = Color(0x1F4D41DF);
  static const Color disabled = Color(0xFF9B9AA6);
  static const Color disabledContainer = Color(0xFFE7E7EC);
  static const Color divider = Color(0xFFE6E6EC);

  // ── Shadows ──
  static const Color retailShadow = Color(0x146C63FF); // 8% opacity
  static const Color retailShadowStrong = Color(0x336C63FF); // 20%
}

/// Dark counterpart of [AppColors]. Hues are held constant while lightness and
/// chroma are re-tuned so contrast ratios stay WCAG-AA on dark surfaces.
class AppColorsDark {
  AppColorsDark._();

  // ── Primary ──
  static const Color primary = Color(0xFFC4C0FF);
  static const Color onPrimary = Color(0xFF1C0090);
  static const Color primaryContainer = Color(0xFF3B2FCB);
  static const Color onPrimaryContainer = Color(0xFFE3DFFF);
  static const Color inversePrimary = Color(0xFF4D41DF);

  // ── Secondary ──
  static const Color secondary = Color(0xFFC7C3FF);
  static const Color onSecondary = Color(0xFF23188C);
  static const Color secondaryContainer = Color(0xFF3E37A6);
  static const Color onSecondaryContainer = Color(0xFFE3DFFF);

  // ── Tertiary ──
  static const Color tertiary = Color(0xFFC3C1FF);
  static const Color onTertiary = Color(0xFF1B0090);
  static const Color tertiaryContainer = Color(0xFF3527CE);
  static const Color onTertiaryContainer = Color(0xFFE2DFFF);

  // ── Error ──
  static const Color error = Color(0xFFFFB4AB);
  static const Color onError = Color(0xFF690005);
  static const Color errorContainer = Color(0xFF93000A);
  static const Color onErrorContainer = Color(0xFFFFDAD6);

  // ── Surface & Background ──
  static const Color surface = Color(0xFF121317);
  static const Color surfaceDim = Color(0xFF121317);
  static const Color surfaceBright = Color(0xFF38393E);
  static const Color surfaceContainerLowest = Color(0xFF0D0E12);
  static const Color surfaceContainerLow = Color(0xFF1A1B20);
  static const Color surfaceContainer = Color(0xFF1E1F24);
  static const Color surfaceContainerHigh = Color(0xFF292A2F);
  static const Color surfaceContainerHighest = Color(0xFF34353A);
  static const Color onSurface = Color(0xFFE4E2E6);
  static const Color onSurfaceVariant = Color(0xFFC7C5D0);
  static const Color inverseSurface = Color(0xFFE4E2E6);
  static const Color inverseOnSurface = Color(0xFF2D3133);
  static const Color surfaceTint = Color(0xFFC4C0FF);
  static const Color background = Color(0xFF121317);

  // ── Outline ──
  static const Color outline = Color(0xFF918F9A);
  static const Color outlineVariant = Color(0xFF46464F);

  // ── Semantic extras ──
  static const Color success = Color(0xFF5FD9A4);
  static const Color successContainer = Color(0xFF00522F);
  static const Color onSuccess = Color(0xFF003921);

  static const Color warning = Color(0xFFFFB870);
  static const Color warningContainer = Color(0xFF6A3B00);
  static const Color onWarning = Color(0xFF4A2800);

  static const Color info = Color(0xFF9FCAFF);
  static const Color infoContainer = Color(0xFF00458F);
  static const Color onInfo = Color(0xFF00315F);

  // ── Interaction states ──
  static const Color hover = Color(0x14C4C0FF);
  static const Color selected = Color(0x29C4C0FF);
  static const Color disabled = Color(0xFF6B6A73);
  static const Color disabledContainer = Color(0xFF2A2B30);
  static const Color divider = Color(0xFF32333A);
}
