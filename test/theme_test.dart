// Guards the design system's core invariants.
//
// The migration to `context.colors` exists so widgets render correctly in both
// brightnesses. These tests pin that: if someone reintroduces a light-only
// token into a widget, contrast collapses and these assertions catch it.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mini_market_pos/theme/app_color_scheme.dart';
import 'package:mini_market_pos/theme/app_theme.dart';
import 'package:mini_market_pos/theme/app_typography.dart';

/// Relative luminance contrast ratio per WCAG 2.1.
double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final lighter = la > lb ? la : lb;
  final darker = la > lb ? lb : la;
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  setUpAll(() {
    // google_fonts otherwise attempts an HTTP fetch for Inter, which the test
    // host stubs out; the failure surfaces asynchronously and fails the test.
    AppTypography.useSystemFontFallback = true;
  });

  group('AppTheme', () {
    test('exposes both brightnesses and enables Material 3', () {
      expect(AppTheme.lightTheme.brightness, Brightness.light);
      expect(AppTheme.darkTheme.brightness, Brightness.dark);
      expect(AppTheme.lightTheme.useMaterial3, isTrue);
      expect(AppTheme.darkTheme.useMaterial3, isTrue);
    });

    test('body text meets WCAG AA against its surface in both themes', () {
      for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
        final cs = theme.colorScheme;
        expect(
          _contrast(cs.onSurface, cs.surface),
          greaterThanOrEqualTo(4.5),
          reason: '${theme.brightness} onSurface vs surface',
        );
        expect(
          _contrast(cs.onPrimary, cs.primary),
          greaterThanOrEqualTo(4.5),
          reason: '${theme.brightness} onPrimary vs primary',
        );
        expect(
          _contrast(cs.onError, cs.error),
          greaterThanOrEqualTo(4.5),
          reason: '${theme.brightness} onError vs error',
        );
      }
    });

    test('secondary text still clears the AA large-text threshold', () {
      for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
        final cs = theme.colorScheme;
        expect(
          _contrast(cs.onSurfaceVariant, cs.surface),
          greaterThanOrEqualTo(3.0),
          reason: '${theme.brightness} onSurfaceVariant vs surface',
        );
      }
    });

    test('buttons no longer force full-width minimum sizing', () {
      // A Size(double.infinity, 56) minimum here used to stretch every dialog
      // action across the screen and overflow narrow phones.
      final style = AppTheme.lightTheme.elevatedButtonTheme.style!;
      final minSize = style.minimumSize!.resolve({})!;
      expect(minSize.width.isFinite, isTrue);
      expect(minSize.height, greaterThanOrEqualTo(48)); // touch target
    });
  });

  group('context.colors', () {
    testWidgets('resolves tokens against the active brightness',
        (tester) async {
      late AppColorTokens lightTokens;
      late AppColorTokens darkTokens;

      // Both themes are mounted in the same tree, so neither reading can be
      // contaminated by a stale element from a previous pump.
      await tester.pumpWidget(
        MaterialApp(
          home: Column(
            children: [
              Theme(
                data: AppTheme.lightTheme,
                child: Builder(builder: (context) {
                  lightTokens = context.colors;
                  return const SizedBox.shrink();
                }),
              ),
              Theme(
                data: AppTheme.darkTheme,
                child: Builder(builder: (context) {
                  darkTokens = context.colors;
                  return const SizedBox.shrink();
                }),
              ),
            ],
          ),
        ),
      );

      // Surfaces and text must invert between themes, not stay constant.
      expect(lightTokens.onSurface, isNot(equals(darkTokens.onSurface)));
      expect(lightTokens.surface, isNot(equals(darkTokens.surface)));

      // Semantic extras Material does not model must also adapt.
      expect(lightTokens.success, isNot(equals(darkTokens.success)));
      expect(lightTokens.warning, isNot(equals(darkTokens.warning)));

      // And they must actually be readable on their own surface.
      expect(
        _contrast(darkTokens.onSurface, darkTokens.surface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(lightTokens.onSurface, lightTokens.surface),
        greaterThanOrEqualTo(4.5),
      );
    });
  });
}
