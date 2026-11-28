import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../remote/failure.dart';
import '../repos/auth_repo.dart';
import 'app_state.dart';
import 'user_model.dart';

export 'app_state.dart';

/// Global session state (who is logged in). Registered as a singleton in DI,
/// read anywhere with `di<AppBloc>()`.
class AppBloc extends Cubit<AppState> {
  AppBloc({required this.authRepo}) : super(const AppState());

  final AuthRepo authRepo;

  String? get token => state.user?.token;

  /// Restores the persisted user session on app start.
  Future<void> restoreSession() async {
    final result = await authRepo.getCurrentUser();
    result.fold(
      (_) {},
      (user) {
        if (user != null) emit(state.copyWith(user: user));
      },
    );
  }

  /// Signs in via [authRepo] and updates session state on success.
  Future<Either<Failure, UserModel>> signIn({
    required AuthProvider provider,
    String? displayName,
  }) async {
    final result = await authRepo.signIn(provider: provider, displayName: displayName);
    result.fold(
      (_) {},
      (user) => emit(state.copyWith(user: user)),
    );
    return result;
  }

  /// Signs out and clears the persisted session.
  Future<void> loggedOut() async {
    await authRepo.signOut();
    emit(state.copyWith(clearUser: true));
  }
}
