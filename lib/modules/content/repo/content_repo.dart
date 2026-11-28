import 'package:dartz/dartz.dart';

import '../../../core/remote/failure.dart';
import '../models/content_bundle.dart';

/// Abstraction for loading the game's sections, categories and questions.
///
/// Offline v1 uses [AssetContentRepo]; a future backend implementation can
/// replace it via DI without touching cubits or screens.
abstract interface class ContentRepo {
  /// Returns the content bundle, using an in-memory cache unless [forceRefresh] is true.
  Future<Either<Failure, ContentBundle>> loadContent({bool forceRefresh = false});
}
