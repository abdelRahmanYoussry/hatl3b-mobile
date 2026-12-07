import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The app's locales.
///
/// Franco is Egyptian Arabic written in Latin letters and digits
/// ("Yalla nel3ab"): `ar` in the Latin script, so `Loc` reads `ar_Latn.arb`.
/// It runs left to right, and Flutter's own widgets (date pickers, tooltips…)
/// use their English texts, see [FrancoFallbackDelegate].
abstract final class AppLocales {
  static const arabic = Locale('ar');
  static const franco = Locale.fromSubtags(languageCode: 'ar', scriptCode: 'Latn');
  static const english = Locale('en');
}

extension AppLocaleX on Locale {
  bool get isFranco => languageCode == 'ar' && scriptCode == 'Latn';

  /// Arabic letters (right to left, Arabic fonts).
  bool get isArabicScript => languageCode == 'ar' && !isFranco;
}

/// Wraps one of Flutter's localization delegates so that Franco loads its
/// English localizations: Latin texts and a left-to-right layout.
class FrancoFallbackDelegate<T> extends LocalizationsDelegate<T> {
  const FrancoFallbackDelegate(this.inner);

  final LocalizationsDelegate<T> inner;

  Locale _map(Locale locale) => locale.isFranco ? AppLocales.english : locale;

  @override
  bool isSupported(Locale locale) => inner.isSupported(_map(locale));

  @override
  Future<T> load(Locale locale) => inner.load(_map(locale));

  @override
  bool shouldReload(covariant FrancoFallbackDelegate<T> old) => inner.shouldReload(old.inner);

  @override
  Type get type => inner.type;

  @override
  String toString() => 'FrancoFallbackDelegate(${describeIdentity(inner)})';
}
