import 'package:equatable/equatable.dart';

import '../../../core/app/account_profile.dart';
import '../../../core/utils/states/generic_state.dart';

/// Which account action [AccountState.action] is about, so a screen shows
/// only its own spinner and error.
enum AccountAction { signUp, signIn, signOut, updateName, deleteAccount }

/// The signed-in Supabase account, for the whole app.
class AccountState extends Equatable {
  const AccountState({
    this.profile = const GenericDataState<AccountProfile>(),
    this.restored = false,
    this.action = const GenericState(),
    this.lastAction,
    this.phoneAvailable = const GenericDataState<bool>(),
  });

  /// The profile; `data == null` means signed out.
  final GenericDataState<AccountProfile> profile;

  /// The saved session was checked on start (the splash waits for it).
  final bool restored;

  /// The last action ([lastAction]) and how it went.
  final GenericState action;
  final AccountAction? lastAction;

  /// The sign-up form's phone check: `false` when the number is taken.
  final GenericDataState<bool> phoneAvailable;

  AccountProfile? get me => profile.data;

  bool get isSignedIn => me != null;

  /// [action] when it is about [kind], else an idle state.
  GenericState actionOf(AccountAction kind) => lastAction == kind ? action : const GenericState();

  AccountState copyWith({
    GenericDataState<AccountProfile>? profile,
    bool? restored,
    GenericState? action,
    AccountAction? lastAction,
    GenericDataState<bool>? phoneAvailable,
  }) =>
      AccountState(
        profile: profile ?? this.profile,
        restored: restored ?? this.restored,
        action: action ?? this.action,
        lastAction: lastAction ?? this.lastAction,
        phoneAvailable: phoneAvailable ?? this.phoneAvailable,
      );

  @override
  List<Object?> get props => [profile, restored, action, lastAction, phoneAvailable];
}
