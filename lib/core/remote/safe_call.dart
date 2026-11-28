import 'package:dartz/dartz.dart';

import '../utils/logger.dart';
import 'failure.dart';

/// Wraps a repo body so it always returns `Either<Failure, T>` and never throws.
///
/// ```dart
/// Future<Either<Failure, List<CategoryModel>>> getCategories() => safeCall(() async {
///   final json = await apiHelper.get(ApiConfig.categories());
///   return validateJsonList(validateMap(json)['data'], CategoryModel.fromJson);
/// });
/// ```
Future<Either<Failure, T>> safeCall<T>(Future<T> Function() body) async {
  try {
    return Right(await body());
  } on Failure catch (f) {
    return Left(f);
  } catch (e, s) {
    logger('safeCall', '$e\n$s');
    return Left(UnknownFailure(e.toString()));
  }
}
