import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/app/app_bloc.dart';
import '../../../core/di/di.dart';
import '../bloc/account_cubit.dart';

/// Who is playing, as the screens show it.
typedef AccountInfo = ({bool signedIn, bool online, String firstName, String fullName, String email});

/// The signed-in account for a screen: the Supabase account when the app has
/// it ([online]), else the offline mock login. Calls [onChanged] on start and
/// on every sign in / out.
class AccountBuilder extends StatefulWidget {
  const AccountBuilder({super.key, required this.builder, this.onChanged});

  final Widget Function(BuildContext context, AccountInfo account) builder;
  final ValueChanged<AccountInfo>? onChanged;

  /// The app runs with Supabase accounts.
  static bool get online => di.isRegistered<AccountCubit>();

  /// The account right now.
  static AccountInfo get current => online ? _fromAccount(di<AccountCubit>().state) : _fromMock(di<AppBloc>().state);

  static AccountInfo _fromAccount(AccountState s) => (
    signedIn: s.isSignedIn,
    online: true,
    firstName: s.me?.firstName ?? '',
    fullName: s.me?.fullName ?? '',
    email: s.me?.email ?? '',
  );

  static AccountInfo _fromMock(AppState s) =>
      (signedIn: s.user != null, online: false, firstName: s.user?.name ?? '', fullName: s.user?.name ?? '', email: '');

  /// Signs out of whichever account the app uses.
  static Future<void> signOut() async {
    if (online) {
      await di<AccountCubit>().signOut();
    } else {
      di<AppBloc>().loggedOut();
    }
  }

  @override
  State<AccountBuilder> createState() => _AccountBuilderState();
}

class _AccountBuilderState extends State<AccountBuilder> {
  @override
  void initState() {
    super.initState();
    widget.onChanged?.call(AccountBuilder.current);
  }

  @override
  Widget build(BuildContext context) {
    if (AccountBuilder.online) {
      return BlocConsumer<AccountCubit, AccountState>(
        bloc: di<AccountCubit>(),
        // Also once the server answers after a start without internet: the
        // balance and the games are asked for again.
        listenWhen: (a, b) =>
            a.isSignedIn != b.isSignedIn || (b.isSignedIn && a.profile.failure != null && b.profile.failure == null),
        listener: (context, s) => widget.onChanged?.call(AccountBuilder._fromAccount(s)),
        builder: (context, s) => widget.builder(context, AccountBuilder._fromAccount(s)),
      );
    }
    return BlocConsumer<AppBloc, AppState>(
      bloc: di<AppBloc>(),
      listenWhen: (a, b) => (a.user == null) != (b.user == null),
      listener: (context, s) => widget.onChanged?.call(AccountBuilder._fromMock(s)),
      builder: (context, s) => widget.builder(context, AccountBuilder._fromMock(s)),
    );
  }
}
