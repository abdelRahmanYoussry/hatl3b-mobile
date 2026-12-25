import 'package:flutter/material.dart';
import 'package:size_config/size_config.dart';

import '../../localization/app_locales.dart';
import '../../utils/text_style_builder.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_fonts.dart';

/// The design's text styles (Figma `AR/*` and `EN/*`), picked per locale:
/// Arabic uses Baloo Bhaijaan 2 + Tajawal, Franco uses Fredoka + Nunito Sans.
///
/// Read with `AppTextStyles.of(context).h2`. Colors default to `textPrimary`;
/// change them with `copyWith(color: ...)` from a token.
class AppTextStyles extends ThemeExtension<AppTextStyles> {
  const AppTextStyles({
    required this.display,
    required this.h1,
    required this.h2,
    required this.h3,
    required this.question,
    required this.score,
    required this.buttonL,
    required this.button,
    required this.bodyL,
    required this.body,
    required this.label,
    required this.caption,
  });

  /// Must be called below SizeConfigInit (it uses `.sp`).
  factory AppTextStyles.forLocale(Locale locale) {
    final ar = locale.isArabicScript;
    final heading = AppFonts.headingFor(locale);
    final body = AppFonts.bodyFor(locale);

    TextStyle style(String family, FontWeight weight, double size, double lineHeight) => TextStyleBuilder(
          fontFamily: family,
          fontWeight: weight,
          fontSize: size.sp,
          height: lineHeight.sp,
          color: AppColors.textPrimary,
        );

    return AppTextStyles(
      display: style(heading, ar ? FontWeight.w800 : FontWeight.w700, 40, 56),
      h1: style(heading, FontWeight.w700, 32, 44),
      h2: style(heading, FontWeight.w700, 24, 36),
      h3: style(heading, ar ? FontWeight.w700 : FontWeight.w600, 20, 32),
      question: style(heading, FontWeight.w600, 22, 36),
      // The question timer; the scoreboard's numbers are bigger
      // (AppDimens.scoreSize).
      score: style(heading, ar ? FontWeight.w800 : FontWeight.w700, 22, 30),
      buttonL: style(heading, ar ? FontWeight.w700 : FontWeight.w600, 18, 28),
      button: style(heading, ar ? FontWeight.w700 : FontWeight.w600, 16, 24),
      bodyL: style(body, ar ? FontWeight.w500 : FontWeight.w400, 16, 28),
      body: style(body, FontWeight.w400, 14, 24),
      label: style(body, FontWeight.w700, 14, 20),
      caption: style(body, ar ? FontWeight.w500 : FontWeight.w600, 12, 20),
    );
  }

  static AppTextStyles of(BuildContext context) => Theme.of(context).extension<AppTextStyles>()!;

  final TextStyle display;
  final TextStyle h1;
  final TextStyle h2;
  final TextStyle h3;
  final TextStyle question;
  final TextStyle score;
  final TextStyle buttonL;
  final TextStyle button;
  final TextStyle bodyL;
  final TextStyle body;
  final TextStyle label;
  final TextStyle caption;

  @override
  AppTextStyles copyWith({
    TextStyle? display,
    TextStyle? h1,
    TextStyle? h2,
    TextStyle? h3,
    TextStyle? question,
    TextStyle? score,
    TextStyle? buttonL,
    TextStyle? button,
    TextStyle? bodyL,
    TextStyle? body,
    TextStyle? label,
    TextStyle? caption,
  }) =>
      AppTextStyles(
        display: display ?? this.display,
        h1: h1 ?? this.h1,
        h2: h2 ?? this.h2,
        h3: h3 ?? this.h3,
        question: question ?? this.question,
        score: score ?? this.score,
        buttonL: buttonL ?? this.buttonL,
        button: button ?? this.button,
        bodyL: bodyL ?? this.bodyL,
        body: body ?? this.body,
        label: label ?? this.label,
        caption: caption ?? this.caption,
      );

  @override
  AppTextStyles lerp(AppTextStyles? other, double t) {
    if (other == null) return this;
    TextStyle l(TextStyle a, TextStyle b) => TextStyle.lerp(a, b, t)!;
    return AppTextStyles(
      display: l(display, other.display),
      h1: l(h1, other.h1),
      h2: l(h2, other.h2),
      h3: l(h3, other.h3),
      question: l(question, other.question),
      score: l(score, other.score),
      buttonL: l(buttonL, other.buttonL),
      button: l(button, other.button),
      bodyL: l(bodyL, other.bodyL),
      body: l(body, other.body),
      label: l(label, other.label),
      caption: l(caption, other.caption),
    );
  }
}
