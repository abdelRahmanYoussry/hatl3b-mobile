import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/config/account_rules.dart';
import '../../../core/remote/backend_error.dart';
import '../../../core/remote/failure.dart';
import '../../../core/repos/account_repo.dart';
import '../../../core/utils/periodic_timer.dart';
import '../../../core/utils/states/generic_state.dart';

/// Forgot password: the email, then the 6-digit code and the new password.
enum PasswordResetStep { email, code, done }

class PasswordResetState extends Equatable {
  const PasswordResetState({
    this.step = PasswordResetStep.email,
    this.email = '',
    this.send = const GenericState(),
    this.reset = const GenericState(),
    this.resendIn = Duration.zero,
  });

  final PasswordResetStep step;
  final String email;

  /// Sending (or re-sending) the code.
  final GenericState send;

  /// Checking the code and setting the new password.
  final GenericState reset;

  /// Time left before the code can be sent again.
  final Duration resendIn;

  bool get canResend => step == PasswordResetStep.code && resendIn == Duration.zero && !send.loading;

  PasswordResetState copyWith({
    PasswordResetStep? step,
    String? email,
    GenericState? send,
    GenericState? reset,
    Duration? resendIn,
  }) =>
      PasswordResetState(
        step: step ?? this.step,
        email: email ?? this.email,
        send: send ?? this.send,
        reset: reset ?? this.reset,
        resendIn: resendIn ?? this.resendIn,
      );

  @override
  List<Object?> get props => [step, email, send, reset, resendIn];
}

/// Runs the forgot-password screens (a fresh cubit each time they open).
/// After the reset the user is signed in, so [onSignedIn] refreshes the
/// account (`AccountCubit.restore` in the app).
class PasswordResetCubit extends Cubit<PasswordResetState> {
  PasswordResetCubit({
    required this.accountRepo,
    required this.onSignedIn,
    this.resendAfter = const Duration(seconds: 60),
    PeriodicTimerFactory? periodic,
  })  : _periodic = periodic ?? Timer.periodic,
        super(const PasswordResetState());

  final AccountRepo accountRepo;
  final Future<void> Function() onSignedIn;

  /// The server refuses a new code sooner than this (Supabase: 60 s).
  final Duration resendAfter;
  final PeriodicTimerFactory _periodic;
  Timer? _countdown;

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
    emit(const PasswordResetState());
  }

  /// Step 2: checks [code] and sets [newPassword]; signs the user in.
  Future<bool> reset({required String code, required String newPassword}) async {
    if (!AccountRules.isValidPassword(newPassword)) {
      emit(state.copyWith(reset: GenericState(failure: BackendFailure(BackendError.weakPassword))));
      return false;
    }
    emit(state.copyWith(reset: const GenericState(loading: true)));
    final result = await accountRepo.resetPassword(email: state.email, code: code.trim(), newPassword: newPassword);
    if (isClosed) return false;
    final failure = result.fold<Failure?>((f) => f, (_) => null);
    if (failure != null) {
      emit(state.copyWith(reset: GenericState(failure: failure)));
      return false;
    }
    _countdown?.cancel();
    await onSignedIn();
    if (isClosed) return true;
    emit(state.copyWith(step: PasswordResetStep.done, reset: const GenericState(success: true), resendIn: Duration.zero));
    return true;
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
        emit(state.copyWith(
          step: PasswordResetStep.code,
          send: const GenericState(success: true),
          reset: const GenericState(),
          resendIn: resendAfter,
        ));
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
