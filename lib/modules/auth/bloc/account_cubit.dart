import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/app/account_profile.dart';
import '../../../core/app/sign_up_request.dart';
import '../../../core/remote/failure.dart';
import '../../../core/repos/account_repo.dart';
import '../../../core/utils/states/generic_state.dart';
import 'account_state.dart';

export 'account_state.dart';

/// The signed-in Supabase account, shared by the whole app (a singleton in
/// DI): restore on start, sign up, sign in, sign out, edit the name, delete.
///
/// Every action returns `true` on success; its failure is in
/// [AccountState.actionOf] for the screen to show.
class AccountCubit extends Cubit<AccountState> {
  AccountCubit({required this.accountRepo}) : super(const AccountState());

  final AccountRepo accountRepo;

  /// Reads the saved session (app start, and after a password reset).
  Future<void> restore() async {
    emit(state.copyWith(profile: state.profile.asLoading()));
    final result = await accountRepo.getCurrentProfile();
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(profile: state.profile.asFailed(failure), restored: true)),
      (profile) => emit(state.copyWith(profile: GenericDataState<AccountProfile>(data: profile), restored: true)),
    );
  }

  /// Creates the account (the request is checked first) and signs in.
  Future<bool> signUp(SignUpRequest request) =>
      _run(AccountAction.signUp, () => accountRepo.signUp(request), _signedIn);

  Future<bool> signIn({required String email, required String password}) =>
      _run(AccountAction.signIn, () => accountRepo.signIn(email: email.trim(), password: password), _signedIn);

  Future<bool> signOut() => _run(AccountAction.signOut, accountRepo.signOut, (_) => _signedOut());

  /// Only the names can change after sign-up.
  Future<bool> updateName({required String firstName, required String lastName}) => _run(
        AccountAction.updateName,
        () => accountRepo.updateName(firstName: firstName.trim(), lastName: lastName.trim()),
        _signedIn,
      );

  /// Deletes the account for good and signs out.
  Future<bool> deleteAccount() => _run(AccountAction.deleteAccount, accountRepo.deleteAccount, (_) => _signedOut());

  /// For the sign-up form, when the phone field is done.
  Future<void> checkPhone({required String countryCode, required String phone}) async {
    emit(state.copyWith(phoneAvailable: const GenericDataState<bool>(loading: true)));
    final result = await accountRepo.isPhoneAvailable(countryCode: countryCode, phone: phone);
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(phoneAvailable: GenericDataState<bool>(failure: failure))),
      (available) => emit(state.copyWith(phoneAvailable: GenericDataState<bool>(data: available))),
    );
  }

  void _signedIn(AccountProfile profile) =>
      emit(state.copyWith(profile: GenericDataState<AccountProfile>(data: profile), restored: true));

  void _signedOut() => emit(state.copyWith(
        profile: const GenericDataState<AccountProfile>(),
        phoneAvailable: const GenericDataState<bool>(),
      ));

  Future<bool> _run<T>(
    AccountAction kind,
    Future<Either<Failure, T>> Function() call,
    void Function(T value) apply,
  ) async {
    emit(state.copyWith(action: const GenericState(loading: true), lastAction: kind));
    final result = await call();
    if (isClosed) return false;
    return result.fold(
      (failure) {
        emit(state.copyWith(action: GenericState(failure: failure), lastAction: kind));
        return false;
      },
      (value) {
        apply(value);
        emit(state.copyWith(action: const GenericState(success: true), lastAction: kind));
        return true;
      },
    );
  }
}
