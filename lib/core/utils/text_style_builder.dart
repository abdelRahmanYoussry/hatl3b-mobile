import 'package:flutter/painting.dart';

import '../theme/tokens/app_fonts.dart';

/// Builds a [TextStyle] from Figma values: [height] is the line height in
/// pixels (as Figma shows it), not a multiplier.
class TextStyleBuilder extends TextStyle {
  const TextStyleBuilder({
    required super.fontWeight,
    required super.fontSize,
    required super.color,
    double? height,
    super.letterSpacing,
    String? fontFamily,
    super.decoration,
  }) : super(
          height: height == null || fontSize == null ? null : height / fontSize,
          fontFamily: fontFamily ?? AppFonts.body,
        );
}
