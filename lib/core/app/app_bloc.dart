import 'package:flutter_bloc/flutter_bloc.dart';

import '../cache/cache_helper.dart';
import '../constants/cache_keys.dart';
import '../utils/data_utils.dart';
import 'app_state.dart';
import 'user_model.dart';

export 'app_state.dart';

/// Global session state (who is logged in). Registered as a singleton in DI,
/// read anywhere with `di<AppBloc>()`.
class AppBloc extends Cubit<AppState> {
  AppBloc({required this.cacheHelper}) : super(const AppState());

  final CacheHelper cacheHelper;

  String? get token => state.user?.token;

  /// Restores the cached user on app start.
  void restoreSession() {
    final user = validateJson(cacheHelper.get(CacheKeys.user), UserModel.fromJson);
    if (user != null) emit(state.copyWith(user: user));
  }

  Future<void> loggedIn(UserModel user) async {
    await cacheHelper.put(CacheKeys.user, user.toJson());
    emit(state.copyWith(user: user));
  }

  Future<void> loggedOut() async {
    await cacheHelper.clear(CacheKeys.user);
    emit(state.copyWith(clearUser: true));
  }
}
