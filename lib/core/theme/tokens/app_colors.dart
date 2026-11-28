import 'package:flutter/painting.dart';

/// Design tokens: the ONLY place raw color values live.
///
/// ⚠️ PLACEHOLDER VALUES: the final palette comes from the new Figma design.
/// When it lands, change the hex values here only; widgets must keep using
/// semantic names (primary, surface, textPrimary...) and never raw hex.
abstract class AppColors {
  // Brand
  static const primary = Color(0xFF5B2A86);
  static const onPrimary = Color(0xFFFFFFFF);
  static const secondary = Color(0xFFF2C94C);
  static const onSecondary = Color(0xFF1B1B1F);
  static const accent = Color(0xFFF2994A);

  // Surfaces
  static const background = Color(0xFFF7F5FA);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceVariant = Color(0xFFEDE8F3);
  static const border = Color(0xFFDAD4E2);

  // Text
  static const textPrimary = Color(0xFF1B1B1F);
  static const textSecondary = Color(0xFF6B6675);
  static const textDisabled = Color(0xFFA9A4B0);

  // States (answer feedback, validation)
  static const success = Color(0xFF2E9E5B);
  static const error = Color(0xFFD64545);
  static const warning = Color(0xFFE5A100);
}
