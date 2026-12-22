import 'dart:async';

import 'account_cubit.dart';

/// Work that follows the signed-in account, whatever screen is open:
/// on sign-in (or a restored session) [onSignedIn] runs once per account
/// (listen to the store, finish purchases left open, send games waiting to
/// sync), and again when the server answers after a start without internet;
/// on sign-out [onSignedOut] runs.
class AccountSession {
  AccountSession({required this.account, required this.onSignedIn, required this.onSignedOut});

  final AccountCubit account;
  final Future<void> Function() onSignedIn;
  final Future<void> Function() onSignedOut;

  StreamSubscription<AccountState>? _subscription;
  String? _userId;
  bool _offline = false;

  /// Starts following [account] (also its current state).
  void start() {
    _subscription ??= account.stream.listen(_onAccount);
    _onAccount(account.state);
  }

  Future<void> _onAccount(AccountState state) async {
    final id = state.me?.id;
    final backOnline = _offline && id != null && !state.profile.loading && state.profile.failure == null;
    if (state.profile.failure != null) _offline = true;
    if (backOnline) _offline = false;
    if (id == _userId) {
      if (backOnline) await onSignedIn();
      return;
    }
    final wasSignedIn = _userId != null;
    _userId = id;
    if (wasSignedIn) await onSignedOut();
    if (id != null) await onSignedIn();
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
  }
}
