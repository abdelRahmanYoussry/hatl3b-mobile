import 'dart:convert';

import 'package:dartz/dartz.dart';

import '../../../core/remote/failure.dart';
import '../../../core/remote/safe_call.dart';
import '../models/content_bundle.dart';
import 'content_repo.dart';

/// Function signature for loading a text asset by key (e.g. `rootBundle.loadString`).
typedef AssetStringLoader = Future<String> Function(String assetPath);

/// Offline [ContentRepo] backed by the bundled JSON asset (`assets/content/content.json`).
class AssetContentRepo implements ContentRepo {
  AssetContentRepo({
    required this.loadAssetString,
    this.assetPath = defaultAssetPath,
  });

  static const String defaultAssetPath = 'assets/content/content.json';
  static const String contentRoot = 'assets/content/';

  final AssetStringLoader loadAssetString;
  final String assetPath;

  ContentBundle? _cache;

  /// Resolves a content-relative media path (e.g. `media/cat_geo.png`) to its
  /// full Flutter asset key (`assets/content/media/cat_geo.png`).
  static String resolveMediaPath(String path) {
    final trimmed = path.trim();
    if (trimmed.startsWith('assets/')) return trimmed;
    return '$contentRoot$trimmed';
  }

  @override
  Future<Either<Failure, ContentBundle>> loadContent({bool forceRefresh = false}) {
    return safeCall(() async {
      if (!forceRefresh && _cache != null) return _cache!;

      final raw = await loadAssetString(assetPath);
      final dynamic decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic> || decoded['sections'] is! List) {
        throw const UnknownFailure('Invalid content.json format');
      }

      final bundle = ContentBundle.fromJson(decoded);
      _cache = bundle;
      return bundle;
    });
  }
}
