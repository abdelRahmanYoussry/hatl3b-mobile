import 'dart:ui';

import '../../localization/app_locales.dart';

/// Brand font families, selected per locale.
///
/// - Headings, buttons, scores and questions: Baloo Bhaijaan 2 (Arabic),
///   Fredoka (Latin: Franco, English).
/// - Body, labels and captions: Tajawal (Arabic), Nunito Sans (Latin).
///
/// Sizes and weights per style live in `AppTextStyles`.
abstract final class AppFonts {
  static const String headingAr = 'BalooBhaijaan2';
  static const String headingEn = 'Fredoka';
  static const String bodyAr = 'Tajawal';
  static const String bodyEn = 'NunitoSans';

  /// Returns the heading font family for [locale].
  static String headingFor(Locale locale) =>
      locale.isArabicScript ? headingAr : headingEn;

  /// Returns the body font family for [locale].
  static String bodyFor(Locale locale) =>
      locale.isArabicScript ? bodyAr : bodyEn;

  static final RegExp _arabicLetters = RegExp('[\u0600-\u06FF]');

  /// The body font for a fixed label in its own script, whatever the app
  /// language (e.g. the language switch shows «عربي» in Tajawal and
  /// "Franco" in Nunito Sans).
  static String bodyForText(String text) => _arabicLetters.hasMatch(text) ? bodyAr : bodyEn;
}
