import 'package:flutter/material.dart';

/// Pattern: each reusable widget that needs styling gets its own ThemeExtension
/// next to it, and is registered once in `app_theme.dart`.
class AppAlertDialogTheme extends ThemeExtension<AppAlertDialogTheme> {
  static AppAlertDialogTheme of(BuildContext context) => Theme.of(context).extension<AppAlertDialogTheme>()!;

  final TextStyle titleStyle;
  final TextStyle messageStyle;

  const AppAlertDialogTheme({required this.titleStyle, required this.messageStyle});

  @override
  AppAlertDialogTheme copyWith({TextStyle? titleStyle, TextStyle? messageStyle}) => AppAlertDialogTheme(
        titleStyle: titleStyle ?? this.titleStyle,
        messageStyle: messageStyle ?? this.messageStyle,
      );

  @override
  AppAlertDialogTheme lerp(AppAlertDialogTheme? other, double t) {
    if (other == null) return this;
    return AppAlertDialogTheme(
      titleStyle: TextStyle.lerp(titleStyle, other.titleStyle, t)!,
      messageStyle: TextStyle.lerp(messageStyle, other.messageStyle, t)!,
    );
  }
}
