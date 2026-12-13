import 'package:hatl3ab/core/di/di.dart';
import 'package:hatl3ab/modules/auth/bloc/account_cubit.dart';
import 'package:hatl3ab/modules/auth/bloc/password_reset_cubit.dart';
import 'package:hatl3ab/modules/auth/bloc/sign_up_cubit.dart';
import 'package:hatl3ab/modules/home/bloc/home_cubit.dart';

import '../home/home_test_kit.dart';
import 'account_cubit_test.dart' show FakeAccountRepo;

/// The screen singletons plus the server account on [repo] (as the app has
/// them with env/dev.json): the account screens, not the test login.
Future<FakeAccountRepo> setUpAccountDi({FakeAccountRepo? repo}) async {
  await setUpScreenDi();
  final accountRepo = repo ?? FakeAccountRepo();
  final account = AccountCubit(accountRepo: accountRepo);
  di.registerSingleton(account);
  di.registerFactory(() => SignUpCubit(accountRepo: accountRepo, account: account));
  di.registerFactory(() => PasswordResetCubit(accountRepo: accountRepo, onSignedIn: account.restore));
  di.registerFactory<HomeCubit>(() => homeCubit(cards: homeCards()));
  return accountRepo;
}
