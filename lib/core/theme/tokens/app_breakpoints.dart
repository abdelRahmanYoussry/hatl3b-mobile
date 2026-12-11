import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Layout breakpoints and the app's orientation.
///
/// The whole app is landscape on every device (decided 2026-12-01; the design
/// frames are 844x390). Tablets (`shortestSide >= 600`) get the tablet layout.
abstract final class AppBreakpoints {
  /// Minimum logical `shortestSide` (dp) considered a tablet.
  static const double tabletShortestSide = 600;

  /// Returns true when [size] meets the tablet breakpoint.
  static bool isTabletSize(Size size) => size.shortestSide >= tabletShortestSide;

  /// Orientations allowed on every device: landscape only.
  static const List<DeviceOrientation> orientations = [
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ];
}

/// Convenience breakpoint getters on [BuildContext].
extension BreakpointContextX on BuildContext {
  /// True when the current screen is a tablet (`shortestSide >= 600`).
  bool get isTablet => AppBreakpoints.isTabletSize(MediaQuery.sizeOf(this));

  /// True when the current screen is a phone (`shortestSide < 600`).
  bool get isPhone => !isTablet;
}
