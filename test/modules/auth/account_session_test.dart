import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/remote/failure.dart';
import 'package:hatl3ab/modules/auth/bloc/account_cubit.dart';
import 'package:hatl3ab/modules/auth/bloc/account_session.dart';

import 'account_cubit_test.dart' show FakeAccountRepo, profile;

void main() {
  late FakeAccountRepo repo;
  late AccountCubit account;
  late AccountSession session;
  late List<String> events;

  setUp(() {
    repo = FakeAccountRepo();
    account = AccountCubit(accountRepo: repo);
    events = [];
    session = AccountSession(
      account: account,
      onSignedIn: () async => events.add('in'),
      onSignedOut: () async => events.add('out'),
    );
  });
  tearDown(() async {
    await session.dispose();
    await account.close();
  });

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('a restored session starts the work once', () async {
    repo.current = Right(profile());
    session.start();
    await account.restore();
    await account.updateName(firstName: 'هند', lastName: 'علي');
    await settle();
    expect(events, ['in']);
  });

  test('started without internet: the work runs again once the server answers', () async {
    repo
      ..current = const Left(NetworkFailure())
      ..saved = profile();
    session.start();
    await account.restore();
    await settle();
    expect(events, ['in']);
    repo.current = Right(profile());
    await account.retryRestore();
    await settle();
    expect(events, ['in', 'in']);
  });

  test('signed out at start: nothing runs', () async {
    session.start();
    await account.restore();
    await settle();
    expect(events, isEmpty);
  });

  test('sign in, sign out, delete', () async {
    session.start();
    await account.signIn(email: 'mona@example.com', password: 'secret123');
    await settle();
    await account.signOut();
    await settle();
    expect(events, ['in', 'out']);

    await account.signIn(email: 'mona@example.com', password: 'secret123');
    await account.deleteAccount();
    await settle();
    expect(events, ['in', 'out', 'in', 'out']);
  });

  test('already signed in when it starts', () async {
    await account.signIn(email: 'mona@example.com', password: 'secret123');
    session.start();
    await settle();
    expect(events, ['in']);
  });
}
