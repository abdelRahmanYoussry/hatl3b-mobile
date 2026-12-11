import 'package:dartz/dartz.dart';

import '../../../core/remote/failure.dart';
import '../../../core/remote/supabase_call.dart';
import '../../../core/remote/supabase_gateway.dart';
import '../../../core/utils/data_utils.dart';
import '../models/catalog_category.dart';
import '../models/catalog_section.dart';
import '../models/game_package.dart';
import '../models/game_settings.dart';
import '../models/home_category.dart';
import '../models/preview_question.dart';
import 'catalog_repo.dart';

/// [CatalogRepo] backed by Supabase tables (`sections`, `categories`,
/// `packages`, `app_settings`), the `remaining_plays` / `get_preview` /
/// `home_categories` RPCs and
/// Storage (`category-images` public, `question-media` private).
class SupabaseCatalogRepo implements CatalogRepo {
  SupabaseCatalogRepo({required this.gateway});

  final SupabaseGateway gateway;

  static const String categoryImagesBucket = 'category-images';
  static const String questionMediaBucket = 'question-media';

  /// How long a signed media URL stays valid.
  static const Duration mediaUrlLifetime = Duration(hours: 1);

  List<CatalogSection>? _sections;
  GameSettings? _settings;

  @override
  Future<Either<Failure, List<CatalogSection>>> getSections({bool forceRefresh = false}) {
    return supabaseCall(() async {
      if (!forceRefresh && _sections != null) return _sections!;

      // Filter on is_active explicitly: admins can read inactive rows too.
      final active = {'is_active': true};
      final sectionRows = await gateway.select('sections', columns: CatalogSection.columns, eq: active);
      final categoryRows = await gateway.select('categories', columns: CatalogCategory.columns, eq: active);

      final categoriesBySection = <String, List<CatalogCategory>>{};
      for (final row in categoryRows) {
        final imagePath = validateString(row['image_path']);
        final category = CatalogCategory.fromJson(
          row,
          imageUrl: imagePath.isEmpty ? '' : gateway.publicStorageUrl(categoryImagesBucket, imagePath),
        );
        categoriesBySection.putIfAbsent(category.sectionId, () => []).add(category);
      }

      final sections = [
        for (final row in sectionRows)
          CatalogSection.fromJson(
            row,
            categories: (categoriesBySection[validateString(row['id'])] ?? [])
              ..sort((a, b) => _bySortThenName(a.sort, b.sort, a.name.ar, b.name.ar)),
          ),
      ]
        ..removeWhere((section) => section.categories.isEmpty)
        ..sort((a, b) => _bySortThenName(a.sort, b.sort, a.name.ar, b.name.ar));

      return _sections = List.unmodifiable(sections);
    });
  }

  @override
  Future<Either<Failure, List<HomeCategory>>> getHomeCategories() {
    return supabaseCall(() async {
      final rows = await gateway.rpc('home_categories');
      return List.unmodifiable([
        for (final row in rows is List ? rows : const [])
          _homeCategory(validateMap(row)),
      ]);
    });
  }

  HomeCategory _homeCategory(Map<String, dynamic> row) {
    final imagePath = validateString(row['image_path']);
    return HomeCategory.fromJson(
      row,
      imageUrl: imagePath.isEmpty ? '' : gateway.publicStorageUrl(categoryImagesBucket, imagePath),
    );
  }

  @override
  Future<Either<Failure, Map<String, int>>> getRemainingPlays() {
    return supabaseCall(() async {
      final rows = await gateway.rpc('remaining_plays');
      return {
        for (final row in rows is List ? rows : const [])
          validateString(validateMap(row)['category_id']): validateInt(validateMap(row)['remaining']),
      };
    });
  }

  @override
  Future<Either<Failure, PreviewQuestion>> getPreview(String categoryId) {
    return supabaseCall(() async {
      final json = validateMap(await gateway.rpc('get_preview', params: {'p_category_id': categoryId}));
      final urls = await gateway.signedStorageUrls(
        questionMediaBucket,
        mediaPathsOf(json),
        expiresIn: mediaUrlLifetime,
      );
      return PreviewQuestion.fromJson(json, mediaUrls: urls);
    });
  }

  @override
  Future<Either<Failure, List<GamePackage>>> getPackages() {
    return supabaseCall(() async {
      final rows = await gateway.select('packages', columns: GamePackage.columns, eq: {'is_active': true});
      return List.unmodifiable(rows.map(GamePackage.fromJson).toList()
        ..sort((a, b) => a.sort != b.sort ? a.sort.compareTo(b.sort) : a.gamesCount.compareTo(b.gamesCount)));
    });
  }

  @override
  Future<Either<Failure, GameSettings>> getSettings({bool forceRefresh = false}) {
    return supabaseCall(() async {
      if (!forceRefresh && _settings != null) return _settings!;
      final rows = await gateway.select('app_settings', columns: GameSettings.columns);
      return _settings = GameSettings.fromRows(rows);
    });
  }

  static int _bySortThenName(int sortA, int sortB, String nameA, String nameB) =>
      sortA != sortB ? sortA.compareTo(sortB) : nameA.compareTo(nameB);
}
