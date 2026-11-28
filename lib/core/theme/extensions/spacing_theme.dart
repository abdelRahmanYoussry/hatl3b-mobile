import 'package:flutter/material.dart';

/// Page paddings shared by all screens: `SpacingTheme.of(context).pagePadding`.
class SpacingTheme extends ThemeExtension<SpacingTheme> {
  static SpacingTheme of(BuildContext context) => Theme.of(context).extension<SpacingTheme>()!;

  final EdgeInsetsGeometry pagePadding;
  final EdgeInsetsGeometry sheetPadding;
  final EdgeInsetsGeometry dialogPadding;

  const SpacingTheme({
    required this.pagePadding,
    required this.sheetPadding,
    required this.dialogPadding,
  });

  @override
  SpacingTheme copyWith({
    EdgeInsetsGeometry? pagePadding,
    EdgeInsetsGeometry? sheetPadding,
    EdgeInsetsGeometry? dialogPadding,
  }) =>
      SpacingTheme(
        pagePadding: pagePadding ?? this.pagePadding,
        sheetPadding: sheetPadding ?? this.sheetPadding,
        dialogPadding: dialogPadding ?? this.dialogPadding,
      );

  @override
  SpacingTheme lerp(SpacingTheme? other, double t) {
    if (other == null) return this;
    return SpacingTheme(
      pagePadding: EdgeInsetsGeometry.lerp(pagePadding, other.pagePadding, t)!,
      sheetPadding: EdgeInsetsGeometry.lerp(sheetPadding, other.sheetPadding, t)!,
      dialogPadding: EdgeInsetsGeometry.lerp(dialogPadding, other.dialogPadding, t)!,
    );
  }
}
