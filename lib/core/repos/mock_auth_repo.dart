import 'package:dartz/dartz.dart';

import '../app/user_model.dart';
import '../cache/cache_helper.dart';
import '../constants/cache_keys.dart';
import '../remote/failure.dart';
import '../remote/safe_call.dart';
import '../utils/data_utils.dart';
import 'auth_repo.dart';

/// Offline mock [AuthRepo] that accepts any sign-in and persists a fake session
/// via [CacheHelper] with zero network calls.
class MockAuthRepo implements AuthRepo {
  MockAuthRepo({required this.cacheHelper});

  final CacheHelper cacheHelper;

  @override
  Future<Either<Failure, UserModel?>> getCurrentUser() {
    return safeCall(() async {
      final user = validateJson(cacheHelper.get(CacheKeys.user), UserModel.fromJson);
      if (user == null || user.id.isEmpty) return null;
      return user;
    });
  }

  @override
  Future<Either<Failure, UserModel>> signIn({
    required AuthProvider provider,
    String? displayName,
  }) {
    return safeCall(() async {
      final trimmed = displayName?.trim() ?? '';
      final name = trimmed.isNotEmpty ? trimmed : _defaultNameFor(provider);
      final user = UserModel(
        id: 'mock_${provider.name}_user',
        name: name,
        token: 'mock-token-${provider.name}',
      );
      await cacheHelper.put(CacheKeys.user, user.toJson());
      return user;
    });
  }

  @override
  Future<Either<Failure, void>> signOut() {
    return safeCall(() async {
      await cacheHelper.clear(CacheKeys.user);
    });
  }

  String _defaultNameFor(AuthProvider provider) {
    switch (provider) {
      case AuthProvider.google:
        return 'لاعب جوجل';
      case AuthProvider.apple:
        return 'لاعب أبل';
      case AuthProvider.guest:
        return 'ضيف هتلعب';
    }
  }
}
