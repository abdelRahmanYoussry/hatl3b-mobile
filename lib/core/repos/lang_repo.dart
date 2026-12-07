import 'package:flutter/widgets.dart';

import '../cache/cache_helper.dart';
import '../constants/cache_keys.dart';
import '../localization/app_locales.dart';

/// Holds the current language and notifies MaterialApp to rebuild on change.
///
/// The player picks Arabic (default) or Franco. English stays in the code
/// (`en.arb`) but is not offered for now.
class LangRepo extends ChangeNotifier {
  LangRepo({required this.cacheHelper});

  final CacheHelper cacheHelper;

  static const arabic = 'ar';
  static const franco = 'franco';

  /// The languages the player can pick, in toggle order.
  static const supported = [arabic, franco];
  static const fallback = arabic;

  String _lang = fallback;

  String get lang => _lang;

  Locale get locale => _lang == franco ? AppLocales.franco : AppLocales.arabic;

  bool get isArabic => _lang == arabic;

  bool get isFranco => _lang == franco;

  /// Call once before runApp. A cached language that is no longer offered
  /// (e.g. `en`) falls back to Arabic.
  void load() {
    final cached = cacheHelper.get(CacheKeys.lang);
    _lang = supported.contains(cached) ? cached as String : fallback;
  }

  Future<void> setLang(String lang) async {
    if (!supported.contains(lang) || lang == _lang) return;
    _lang = lang;
    await cacheHelper.put(CacheKeys.lang, lang);
    notifyListeners();
  }

  /// Arabic ⇄ Franco.
  Future<void> toggle() => setLang(isArabic ? franco : arabic);
}
