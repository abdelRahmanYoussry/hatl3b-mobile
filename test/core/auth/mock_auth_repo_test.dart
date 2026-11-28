import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/app/app_bloc.dart';
import 'package:hatl3ab/core/cache/cache_helper.dart';
import 'package:hatl3ab/core/repos/auth_repo.dart';
import 'package:hatl3ab/core/repos/mock_auth_repo.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late CacheHelper cacheHelper;
  late MockAuthRepo authRepo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    cacheHelper = CacheHelper(prefs);
    authRepo = MockAuthRepo(cacheHelper: cacheHelper);
  });

  group('MockAuthRepo', () {
    test('returns null when signed out, persists fake session on signIn, clears on signOut', () async {
      final initial = await authRepo.getCurrentUser();
      expect(initial.getOrElse(() => null), isNull);

      final signedIn = await authRepo.signIn(provider: AuthProvider.google);
      expect(signedIn.isRight(), isTrue);
      final user = signedIn.getOrElse(() => throw StateError('expected user'));
      expect(user.id, 'mock_google_user');
      expect(user.token, isNotEmpty);

      final restored = await authRepo.getCurrentUser();
      expect(restored.getOrElse(() => null), user);

      await authRepo.signOut();
      final afterSignOut = await authRepo.getCurrentUser();
      expect(afterSignOut.getOrElse(() => user), isNull);
    });

    test('uses custom displayName when provided', () async {
      final result = await authRepo.signIn(
        provider: AuthProvider.apple,
        displayName: 'عبدالرحمن',
      );
      expect(result.getOrElse(() => throw StateError('expected user')).name, 'عبدالرحمن');
    });
  });

  group('AppBloc wired to AuthRepo', () {
    test('signIn updates state, persists across AppBloc instances, and loggedOut clears it', () async {
      final bloc1 = AppBloc(authRepo: authRepo);
      expect(bloc1.state.isLoggedIn, isFalse);

      final res = await bloc1.signIn(provider: AuthProvider.guest, displayName: 'أحمد');
      expect(res.isRight(), isTrue);
      expect(bloc1.state.isLoggedIn, isTrue);
      expect(bloc1.state.user?.name, 'أحمد');
      expect(bloc1.token, isNotNull);

      // New AppBloc instance restores the persisted session
      final bloc2 = AppBloc(authRepo: authRepo);
      await bloc2.restoreSession();
      expect(bloc2.state.isLoggedIn, isTrue);
      expect(bloc2.state.user?.name, 'أحمد');

      // Logging out clears state and cache
      await bloc2.loggedOut();
      expect(bloc2.state.isLoggedIn, isFalse);
      expect(bloc2.token, isNull);

      final bloc3 = AppBloc(authRepo: authRepo);
      await bloc3.restoreSession();
      expect(bloc3.state.isLoggedIn, isFalse);

      await bloc1.close();
      await bloc2.close();
      await bloc3.close();
    });
  });
}
