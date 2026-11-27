import 'package:flutter/material.dart';

/// Responsive breakpoints and adaptive grid helpers for mobile, tablet, and desktop.
class ResponsiveLayout {
  ResponsiveLayout._();

  static const double tabletBreakpoint = 640;
  static const double desktopBreakpoint = 1024;

  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < tabletBreakpoint;

  static bool isTablet(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return w >= tabletBreakpoint && w < desktopBreakpoint;
  }

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= desktopBreakpoint;

  static int gridColumns(
    BuildContext context, {
    int mobile = 2,
    int tablet = 3,
    int desktop = 4,
  }) {
    final w = MediaQuery.sizeOf(context).width;
    if (w >= desktopBreakpoint) return desktop;
    if (w >= tabletBreakpoint) return tablet;
    return mobile;
  }
}
