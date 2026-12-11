import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/config/account_rules.dart';
import '../../../core/remote/backend_error.dart';
import '../../../core/remote/failure.dart';
import '../../../core/repos/account_repo.dart';
import '../../../core/utils/periodic_timer.dart';
import '../../../core/utils/states/generic_state.dart';

/// Forgot password: the email, the 6-digit code, then the new password.
enum PasswordResetStep { email, code, password, done }

class PasswordResetState extends Equatable {
  const PasswordResetState({
    this.step = PasswordResetStep.email,
    this.email = '',
    this.send = const GenericState(),
    this.verify = const GenericState(),
    this.save = const GenericState(),
    this.resendIn = Duration.zero,
    this.codeExpired = false,
  });

  final PasswordResetStep step;
  final String email;

  /// Sending (or re-sending) the code.
  final GenericState send;

  /// Checking the code.
  final GenericState verify;

  /// Saving the new password.
  final GenericState save;

  /// Time left before the code can be sent again.
  final Duration resendIn;

  /// The last code is older than [PasswordResetCubit.codeLifetime]: the
  /// server answers the same for a wrong and an expired code, so the app
  /// tells them apart by time.
  final bool codeExpired;

  bool get canResend => step == PasswordResetStep.code && resendIn == Duration.zero && !send.loading;

  PasswordResetState copyWith({
    PasswordResetStep? step,
    String? email,
    GenericState? send,
    GenericState? verify,
    GenericState? save,
    Duration? resendIn,
    bool? codeExpired,
  }) => PasswordResetState(
    step: step ?? this.step,
    email: email ?? this.email,
    send: send ?? this.send,
    verify: verify ?? this.verify,
    save: save ?? this.save,
    resendIn: resendIn ?? this.resendIn,
    codeExpired: codeExpired ?? this.codeExpired,
  );

  @override
  List<Object?> get props => [step, email, send, verify, save, resendIn, codeExpired];
}

/// Runs the forgot-password screens (a fresh cubit each time they open).
/// The right code signs the user in, so [onSignedIn] refreshes the account
/// (`AccountCubit.restore` in the app).
class PasswordResetCubit extends Cubit<PasswordResetState> {
  PasswordResetCubit({
    required this.accountRepo,
    required this.onSignedIn,
    this.resendAfter = const Duration(seconds: 60),
    this.codeLifetime = const Duration(hours: 1),
    PeriodicTimerFactory? periodic,
    DateTime Function()? now,
  }) : _periodic = periodic ?? Timer.periodic,
       _now = now ?? DateTime.now,
       super(const PasswordResetState());

  /// Digits in the emailed code.
  static const int codeLength = 6;

  final AccountRepo accountRepo;
  final Future<void> Function() onSignedIn;

  /// The server refuses a new code sooner than this (Supabase: 60 s).
  final Duration resendAfter;

  /// How long a code works (Supabase `otp_expiry`: 1 hour).
  final Duration codeLifetime;
  final PeriodicTimerFactory _periodic;
  final DateTime Function() _now;
  Timer? _countdown;
  DateTime? _sentAt;

  /// Step 1: emails the code, then moves to the code step.
  Future<bool> sendCode(String email) async {
    final clean = email.trim();
    if (!AccountRules.isValidEmail(clean)) {
      emit(state.copyWith(send: GenericState(failure: BackendFailure(BackendError.invalidEmail))));
      return false;
    }
    return _send(clean);
  }

  /// On the code step, once [PasswordResetState.canResend].
  Future<bool> resendCode() async {
    if (!state.canResend) return false;
    return _send(state.email);
  }

  /// Back to the email step (wrong address).
  void changeEmail() {
    _countdown?.cancel();
    _sentAt = null;
    emit(const PasswordResetState());
  }

  /// The user is editing the code: clears the last error.
  void codeChanged() {
    if (state.verify.failure != null) emit(state.copyWith(verify: const GenericState()));
  }

  /// Step 2: checks [code]; the right one signs the user in.
  Future<bool> verifyCode(String code) async {
    final clean = code.trim();
    if (clean.length != codeLength || state.verify.loading) return false;
    final failure = BackendFailure(BackendError.invalidResetCode);
    final sentAt = _sentAt;
    if (sentAt != null && _now().difference(sentAt) > codeLifetime) {
      emit(state.copyWith(verify: GenericState(failure: failure), codeExpired: true));
      return false;
    }
    emit(state.copyWith(verify: const GenericState(loading: true)));
    final result = await accountRepo.verifyResetCode(email: state.email, code: clean);
    if (isClosed) return false;
    final error = result.fold<Failure?>((f) => f, (_) => null);
    if (error != null) {
      emit(state.copyWith(verify: GenericState(failure: error)));
      return false;
    }
    _countdown?.cancel();
    await onSignedIn();
    if (isClosed) return true;
    emit(
      state.copyWith(
        step: PasswordResetStep.password,
        verify: const GenericState(success: true),
        resendIn: Duration.zero,
      ),
    );
    return true;
  }

  /// Step 3: the new password.
  Future<bool> savePassword(String newPassword) async {
    if (!AccountRules.isValidPassword(newPassword)) {
      emit(state.copyWith(save: GenericState(failure: BackendFailure(BackendError.weakPassword))));
      return false;
    }
    emit(state.copyWith(save: const GenericState(loading: true)));
    final result = await accountRepo.setNewPassword(newPassword);
    if (isClosed) return false;
    return result.fold(
      (failure) {
        emit(state.copyWith(save: GenericState(failure: failure)));
        return false;
      },
      (_) {
        emit(state.copyWith(step: PasswordResetStep.done, save: const GenericState(success: true)));
        return true;
      },
    );
  }

  Future<bool> _send(String email) async {
    emit(state.copyWith(email: email, send: const GenericState(loading: true)));
    final result = await accountRepo.sendPasswordResetCode(email);
    if (isClosed) return false;
    return result.fold(
      (failure) {
        emit(state.copyWith(send: GenericState(failure: failure)));
        return false;
      },
      (_) {
        _sentAt = _now();
        emit(
          state.copyWith(
            step: PasswordResetStep.code,
            send: const GenericState(success: true),
            verify: const GenericState(),
            resendIn: resendAfter,
            codeExpired: false,
          ),
        );
        _startCountdown();
        return true;
      },
    );
  }

  void _startCountdown() {
    _countdown?.cancel();
    _countdown = _periodic(const Duration(seconds: 1), (timer) {
      if (isClosed) return timer.cancel();
      final left = state.resendIn - const Duration(seconds: 1);
      if (left <= Duration.zero) {
        timer.cancel();
        emit(state.copyWith(resendIn: Duration.zero));
      } else {
        emit(state.copyWith(resendIn: left));
      }
    });
  }

  @override
  Future<void> close() {
    _countdown?.cancel();
    return super.close();
  }
}
