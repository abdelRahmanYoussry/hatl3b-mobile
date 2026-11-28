import 'package:flutter/painting.dart';

/// Design tokens: the ONLY place raw color values live.
///
/// Widgets must use semantic names (`AppColors.primary`, `colorScheme.surface`,
/// ThemeExtensions) and never raw hex values.
///
/// Brand contrast rules:
/// - Never use yellow (`accent`) text on a light background.
/// - White text on `action` orange must be bold and large.
abstract final class AppColors {
  // Brand (final)
  /// Hatl3ab Purple.
  static const primary = Color(0xFF430272);
  static const onPrimary = Color(0xFFFFFFFF);

  /// Play Yellow. Never use as text on a light background.
  static const accent = Color(0xFFFCD405);
  static const onAccent = dark;

  /// Action Orange. White text on this surface must be bold and large.
  static const action = Color(0xFFF85810);
  static const onAction = Color(0xFFFFFFFF);

  /// Midnight Purple.
  static const dark = Color(0xFF28034B);
  static const onDark = Color(0xFFFFFFFF);

  /// Electric Violet.
  static const highlight = Color(0xFFAD3EF9);
  static const onHighlight = Color(0xFFFFFFFF);

  // Surfaces
  /// Soft White.
  static const background = Color(0xFFFBF8F9);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceVariant = Color(0xFFF2ECF5);
  static const border = Color(0xFFDFD5E6);

  // Text
  static const textPrimary = dark;
  static const textSecondary = Color(0xFF685A75);
  static const textDisabled = Color(0xFFA9A0B2);

  // Teams
  static const teamA = primary;
  static const onTeamA = onPrimary;
  static const teamB = action;
  static const onTeamB = onAction;

  // States (answer feedback, validation, timer expiry)
  // TODO(design): finalize success / error / warning colors.
  static const success = Color(0xFF2E9E5B);
  // TODO(design): finalize success / error / warning colors.
  static const error = Color(0xFFD64545);
  // TODO(design): finalize success / error / warning colors.
  static const warning = Color(0xFFE5A100);
  static const onState = Color(0xFFFFFFFF);
}
