import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../modules/categories/bloc/categories_bloc.dart';
import '../../modules/categories/repo/categories_repo.dart';
import '../app/app_bloc.dart';
import '../cache/cache_helper.dart';
import '../navigation/nav_obs.dart';
import '../remote/api_helper.dart';
import '../repos/lang_repo.dart';

final di = GetIt.instance;

/// Registration rules (same as drivethrough):
/// - core services & repos → singletons
/// - page blocs → factories (a fresh bloc each time a page opens)
Future<void> initDI() async {
  // ---------- core ----------
  final prefs = await SharedPreferences.getInstance();
  di.registerSingleton(CacheHelper(prefs));
  di.registerSingleton(NavObs());
  di.registerSingleton(LangRepo(cacheHelper: di())..load());
  di.registerSingleton(AppBloc(cacheHelper: di())..restoreSession());
  di.registerLazySingleton<ApiHelper>(
    () => DioApiHelper(
      tokenProvider: () => di<AppBloc>().token,
      langProvider: () => di<LangRepo>().lang,
    ),
  );

  // ---------- repos ----------
  di.registerLazySingleton(() => CategoriesRepo(apiHelper: di()));

  // ---------- blocs ----------
  di.registerFactory(() => CategoriesBloc(categoriesRepo: di()));
}
