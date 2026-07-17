import 'package:flutter/material.dart';
import '../../utils/constants.dart';

enum DeviceType { mobile, tablet, desktop }

class Responsive {
  Responsive._();

  static double width(BuildContext context) => MediaQuery.sizeOf(context).width;

  static bool isMobile(BuildContext context) =>
      width(context) < AppConstants.mobileBreakpoint;

  static bool isTablet(BuildContext context) =>
      width(context) >= AppConstants.mobileBreakpoint &&
      width(context) < AppConstants.tabletBreakpoint;

  static bool isDesktop(BuildContext context) =>
      width(context) >= AppConstants.tabletBreakpoint;

  static DeviceType deviceType(BuildContext context) {
    final w = width(context);
    if (w < AppConstants.mobileBreakpoint) return DeviceType.mobile;
    if (w < AppConstants.tabletBreakpoint) return DeviceType.tablet;
    return DeviceType.desktop;
  }

  static bool isMobileWidth(double w) => w < AppConstants.mobileBreakpoint;

  static bool isTabletWidth(double w) =>
      w >= AppConstants.mobileBreakpoint && w < AppConstants.tabletBreakpoint;

  static bool isDesktopWidth(double w) => w >= AppConstants.tabletBreakpoint;

  static T value<T>(
    BuildContext context, {
    required T mobile,
    required T tablet,
    required T desktop,
  }) {
    switch (deviceType(context)) {
      case DeviceType.mobile:
        return mobile;
      case DeviceType.tablet:
        return tablet;
      case DeviceType.desktop:
        return desktop;
    }
  }

  static T valueWidth<T>(
    double w, {
    required T mobile,
    required T tablet,
    required T desktop,
  }) {
    if (isMobileWidth(w)) return mobile;
    if (isTabletWidth(w)) return tablet;
    return desktop;
  }

  static double dialogWidth(BuildContext context, double idealWidth) {
    final available = width(context) - 48;
    return idealWidth < available ? idealWidth : available;
  }
}
