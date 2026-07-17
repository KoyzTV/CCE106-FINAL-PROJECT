import 'package:flutter/material.dart';

class AppShadows {
  AppShadows._();

  static const Color _lightTint = Color(0x144D41DF);
  static const Color _lightAmbient = Color(0x0F0B0B1A);
  static const Color _darkAmbient = Color(0x66000000);

  static List<BoxShadow> soft(Brightness brightness) {
    if (brightness == Brightness.dark) {
      return const [
        BoxShadow(color: _darkAmbient, blurRadius: 8, offset: Offset(0, 2)),
      ];
    }
    return const [
      BoxShadow(color: _lightAmbient, blurRadius: 2, offset: Offset(0, 1)),
      BoxShadow(color: _lightTint, blurRadius: 12, offset: Offset(0, 4)),
    ];
  }

  static List<BoxShadow> medium(Brightness brightness) {
    if (brightness == Brightness.dark) {
      return const [
        BoxShadow(color: _darkAmbient, blurRadius: 16, offset: Offset(0, 4)),
      ];
    }
    return const [
      BoxShadow(color: _lightAmbient, blurRadius: 4, offset: Offset(0, 2)),
      BoxShadow(color: _lightTint, blurRadius: 20, offset: Offset(0, 8)),
    ];
  }

  /// Level 3 — dialogs, menus, popovers.
  static List<BoxShadow> strong(Brightness brightness) {
    if (brightness == Brightness.dark) {
      return const [
        BoxShadow(
            color: Color(0x99000000), blurRadius: 28, offset: Offset(0, 10)),
      ];
    }
    return const [
      BoxShadow(color: Color(0x1A0B0B1A), blurRadius: 8, offset: Offset(0, 4)),
      BoxShadow(
          color: Color(0x1F4D41DF), blurRadius: 32, offset: Offset(0, 14)),
    ];
  }

  /// Convenience overloads that read brightness from the current theme.
  static List<BoxShadow> softOf(BuildContext context) =>
      soft(Theme.of(context).brightness);

  static List<BoxShadow> mediumOf(BuildContext context) =>
      medium(Theme.of(context).brightness);

  static List<BoxShadow> strongOf(BuildContext context) =>
      strong(Theme.of(context).brightness);
}
