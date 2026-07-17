import 'package:flutter/widgets.dart';

class AppSpacing {
  AppSpacing._();

  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 40;
  static const double huge = 48;
  static const double giant = 56;
  static const double massive = 64;

  static const Widget gapXxs = SizedBox(height: xxs, width: xxs);
  static const Widget gapXs = SizedBox(height: xs, width: xs);

  static const Widget vXxs = SizedBox(height: xxs);
  static const Widget vXs = SizedBox(height: xs);
  static const Widget vSm = SizedBox(height: sm);
  static const Widget vMd = SizedBox(height: md);
  static const Widget vLg = SizedBox(height: lg);
  static const Widget vXl = SizedBox(height: xl);
  static const Widget vXxl = SizedBox(height: xxl);

  static const Widget hXxs = SizedBox(width: xxs);
  static const Widget hXs = SizedBox(width: xs);
  static const Widget hSm = SizedBox(width: sm);
  static const Widget hMd = SizedBox(width: md);
  static const Widget hLg = SizedBox(width: lg);
  static const Widget hXl = SizedBox(width: xl);

  static const EdgeInsets pagePaddingMobile =
      EdgeInsets.symmetric(horizontal: md, vertical: md);
  static const EdgeInsets pagePaddingTablet =
      EdgeInsets.symmetric(horizontal: xl, vertical: lg);
  static const EdgeInsets pagePaddingDesktop =
      EdgeInsets.symmetric(horizontal: xxl, vertical: xl);

  static const double maxContentWidth = 1200;
  static const double maxFormWidth = 480;
  static const double maxReadingWidth = 720;
}
