import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Brightness-aware access to the full design token palette.
///
/// `AppColors` holds the *light* values only, so referencing it directly inside
/// a widget makes that widget unable to render in dark mode (near-black text on
/// a near-black surface). Reading through `context.colors` resolves each token
/// against the active theme instead.
///
/// Anything Material already models lives on [ColorScheme]; the extras
/// (success / warning / info and the interaction states) are resolved from the
/// light or dark token class.
extension AppColorsContext on BuildContext {
  AppColorTokens get colors => AppColorTokens._(Theme.of(this));
}

class AppColorTokens {
  final ThemeData _theme;
  const AppColorTokens._(this._theme);

  ColorScheme get _cs => _theme.colorScheme;
  bool get _isDark => _theme.brightness == Brightness.dark;
  Color get primary => _cs.primary;
  Color get onPrimary => _cs.onPrimary;
  Color get primaryContainer => _cs.primaryContainer;
  Color get onPrimaryContainer => _cs.onPrimaryContainer;
  Color get inversePrimary => _cs.inversePrimary;
  Color get primaryFixed =>
      _isDark ? AppColorsDark.primaryContainer : AppColors.primaryFixed;
  Color get primaryFixedDim =>
      _isDark ? AppColorsDark.primary : AppColors.primaryFixedDim;

  Color get secondary => _cs.secondary;
  Color get onSecondary => _cs.onSecondary;
  Color get secondaryContainer => _cs.secondaryContainer;
  Color get onSecondaryContainer => _cs.onSecondaryContainer;

  Color get tertiary => _cs.tertiary;
  Color get onTertiary => _cs.onTertiary;
  Color get tertiaryContainer => _cs.tertiaryContainer;
  Color get onTertiaryContainer => _cs.onTertiaryContainer;

  Color get error => _cs.error;
  Color get onError => _cs.onError;
  Color get errorContainer => _cs.errorContainer;
  Color get onErrorContainer => _cs.onErrorContainer;

  Color get surface => _cs.surface;
  Color get background => _cs.surface;
  Color get onBackground => _cs.onSurface;
  Color get surfaceContainerLowest => _cs.surfaceContainerLowest;
  Color get surfaceContainerLow => _cs.surfaceContainerLow;
  Color get surfaceContainer => _cs.surfaceContainer;
  Color get surfaceContainerHigh => _cs.surfaceContainerHigh;
  Color get surfaceContainerHighest => _cs.surfaceContainerHighest;
  Color get surfaceVariant => _cs.surfaceContainerHighest;
  Color get onSurface => _cs.onSurface;
  Color get onSurfaceVariant => _cs.onSurfaceVariant;
  Color get inverseSurface => _cs.inverseSurface;
  Color get onInverseSurface => _cs.onInverseSurface;

  Color get outline => _cs.outline;
  Color get outlineVariant => _cs.outlineVariant;

  // ── Semantic extras Material does not model ──
  Color get success => _isDark ? AppColorsDark.success : AppColors.success;
  Color get onSuccess =>
      _isDark ? AppColorsDark.onSuccess : AppColors.onSuccess;
  Color get successContainer =>
      _isDark ? AppColorsDark.successContainer : AppColors.successContainer;

  Color get warning => _isDark ? AppColorsDark.warning : AppColors.warning;
  Color get onWarning =>
      _isDark ? AppColorsDark.onWarning : AppColors.onWarning;
  Color get warningContainer =>
      _isDark ? AppColorsDark.warningContainer : AppColors.warningContainer;

  Color get info => _isDark ? AppColorsDark.info : AppColors.info;
  Color get onInfo => _isDark ? AppColorsDark.onInfo : AppColors.onInfo;
  Color get infoContainer =>
      _isDark ? AppColorsDark.infoContainer : AppColors.infoContainer;

  // ── Interaction states ──
  Color get hover => _isDark ? AppColorsDark.hover : AppColors.hover;
  Color get selected => _isDark ? AppColorsDark.selected : AppColors.selected;
  Color get disabled => _isDark ? AppColorsDark.disabled : AppColors.disabled;
  Color get disabledContainer =>
      _isDark ? AppColorsDark.disabledContainer : AppColors.disabledContainer;
  Color get divider => _isDark ? AppColorsDark.divider : AppColors.divider;

  /// Text/icon colour that always reads on top of [primary].
  Color get onPrimarySurface => _cs.onPrimary;

  /// A surface tinted toward the brand colour, for hero/primary cards.
  Color get primarySurface =>
      _isDark ? AppColorsDark.primaryContainer : AppColors.primary;
}
