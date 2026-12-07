import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/cache/cache_helper.dart';
import 'package:hatl3ab/core/constants/cache_keys.dart';
import 'package:hatl3ab/core/localization/app_locales.dart';
import 'package:hatl3ab/core/repos/lang_repo.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// [prefs] hold raw stored values (CacheHelper stores JSON).
Future<LangRepo> load(Map<String, Object> prefs) async {
  SharedPreferences.setMockInitialValues(prefs);
  return LangRepo(cacheHelper: CacheHelper(await SharedPreferences.getInstance()))..load();
}

void main() {
  test('Arabic by default', () async {
    final repo = await load({});
    expect(repo.lang, 'ar');
    expect(repo.locale, AppLocales.arabic);
  });

  test('toggle switches Arabic and Franco and remembers it', () async {
    final repo = await load({});
    var notified = 0;
    repo.addListener(() => notified++);

    await repo.toggle();
    expect(repo.isFranco, isTrue);
    expect(repo.locale, AppLocales.franco);
    expect(repo.cacheHelper.get(CacheKeys.lang), 'franco');

    await repo.toggle();
    expect(repo.isArabic, isTrue);
    expect(notified, 2);
  });

  test('English is not offered: a cached en falls back to Arabic', () async {
    final repo = await load({CacheKeys.lang: '"en"'});
    expect(repo.lang, 'ar');
    await repo.setLang('en');
    expect(repo.lang, 'ar');
  });

  test('a cached Franco is kept', () async {
    expect((await load({CacheKeys.lang: '"franco"'})).locale, AppLocales.franco);
  });
}
