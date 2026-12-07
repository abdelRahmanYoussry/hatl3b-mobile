import 'dart:ui';

import '../../localization/app_locales.dart';

/// Brand font families, selected per locale.
///
/// - Headings: Baloo Bhaijaan 2 Bold (Arabic), Fredoka Bold (Latin: Franco, English).
/// - Body: Tajawal (Arabic), Nunito Sans (Latin: Franco, English).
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
}
