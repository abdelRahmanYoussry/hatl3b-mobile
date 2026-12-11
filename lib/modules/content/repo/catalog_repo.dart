import 'package:dartz/dartz.dart';

import '../../../core/remote/failure.dart';
import '../models/catalog_section.dart';
import '../models/game_package.dart';
import '../models/game_settings.dart';
import '../models/home_category.dart';
import '../models/preview_question.dart';

/// What the backend shows before a game starts: sections and categories,
/// plays left, the "try it" question, store packages and the game numbers.
///
/// [SupabaseCatalogRepo] talks to Supabase. The question bank is never sent to
/// the app; `start_game` returns the questions of one game.
abstract interface class CatalogRepo {
  /// Active sections with their active categories, sorted. Cached in memory
  /// unless [forceRefresh] is true.
  Future<Either<Failure, List<CatalogSection>>> getSections({bool forceRefresh = false});

  /// The home carousel cards, in order (`home_categories`). Works signed out.
  Future<Either<Failure, List<HomeCategory>>> getHomeCategories();

  /// `categoryId -> games left` for the current user (all categories when
  /// signed out).
  Future<Either<Failure, Map<String, int>>> getRemainingPlays();

  /// The "try it" question of [categoryId], with signed media URLs.
  Future<Either<Failure, PreviewQuestion>> getPreview(String categoryId);

  /// Active store packages, sorted.
  Future<Either<Failure, List<GamePackage>>> getPackages();

  /// Game numbers. Cached in memory unless [forceRefresh] is true.
  Future<Either<Failure, GameSettings>> getSettings({bool forceRefresh = false});
}
