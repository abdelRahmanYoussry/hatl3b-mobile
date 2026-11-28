import 'package:flutter/painting.dart';

/// Builds a [TextStyle] from design values: [height] is the line height in
/// pixels (as Figma shows it), not a multiplier.
///
/// When [fontFamily] is omitted, the style inherits `ThemeData.fontFamily`
/// (which is set per locale via `AppFonts.bodyFor`).
class TextStyleBuilder extends TextStyle {
  const TextStyleBuilder({
    required super.fontWeight,
    required super.fontSize,
    required super.color,
    double? height,
    super.letterSpacing,
    super.fontFamily,
    super.decoration,
  }) : super(
          height: height == null || fontSize == null ? null : height / fontSize,
        );
}
