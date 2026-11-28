import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Responsive breakpoints for phone vs tablet layouts.
///
/// Phones (`shortestSide < 600`) are locked to portrait.
/// Tablets (`shortestSide >= 600`) use the tablet layout and may rotate freely.
abstract final class AppBreakpoints {
  /// Minimum logical `shortestSide` (dp) considered a tablet.
  static const double tabletShortestSide = 600;

  /// Returns true when [size] meets the tablet breakpoint.
  static bool isTabletSize(Size size) => size.shortestSide >= tabletShortestSide;

  /// Orientations allowed for phones (portrait only).
  static const List<DeviceOrientation> phoneOrientations = [
    DeviceOrientation.portraitUp,
  ];

  /// Orientations allowed for tablets (all orientations).
  static const List<DeviceOrientation> tabletOrientations = [
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ];

  /// Returns the allowed device orientations for [size].
  static List<DeviceOrientation> preferredOrientationsFor(Size size) =>
      isTabletSize(size) ? tabletOrientations : phoneOrientations;
}

/// Convenience breakpoint getters on [BuildContext].
extension BreakpointContextX on BuildContext {
  /// True when the current screen is a tablet (`shortestSide >= 600`).
  bool get isTablet => AppBreakpoints.isTabletSize(MediaQuery.sizeOf(this));

  /// True when the current screen is a phone (`shortestSide < 600`).
  bool get isPhone => !isTablet;
}
