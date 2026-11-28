import 'package:flutter/widgets.dart';

import '../cache/cache_helper.dart';
import '../constants/cache_keys.dart';

/// Holds the current language and notifies MaterialApp to rebuild on change.
/// (In drivethrough this was split between LangRepo and LocaleProvider.)
class LangRepo extends ChangeNotifier {
  LangRepo({required this.cacheHelper});

  final CacheHelper cacheHelper;

  static const supported = ['ar', 'en'];
  static const fallback = 'ar';

  String _lang = fallback;

  String get lang => _lang;

  Locale get locale => Locale(_lang);

  bool get isArabic => _lang == 'ar';

  /// Call once before runApp.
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

  Future<void> toggle() => setLang(isArabic ? 'en' : 'ar');
}
