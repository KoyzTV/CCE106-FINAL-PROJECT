import 'package:flutter/widgets.dart';

class AppRadius {
  AppRadius._();

  static const double xs = 8;
  static const double sm = 12;
  static const double md = 14;
  static const double lg = 18;
  static const double xl = 24;
  static const double xxl = 28;
  static const double pill = 999;
  static const double button = 12;
  static const double card = 18;
  static const double dialog = 24;
  static const double bottomSheet = 28;
  static const double image = 18;
  static const double input = 14;
  static const double chip = pill;

  static const BorderRadius buttonRadius =
      BorderRadius.all(Radius.circular(button));
  static const BorderRadius cardRadius =
      BorderRadius.all(Radius.circular(card));
  static const BorderRadius dialogRadius =
      BorderRadius.all(Radius.circular(dialog));
  static const BorderRadius imageRadius =
      BorderRadius.all(Radius.circular(image));
  static const BorderRadius inputRadius =
      BorderRadius.all(Radius.circular(input));
  static const BorderRadius pillRadius =
      BorderRadius.all(Radius.circular(pill));

  static const BorderRadius bottomSheetRadius = BorderRadius.only(
    topLeft: Radius.circular(bottomSheet),
    topRight: Radius.circular(bottomSheet),
  );
}
