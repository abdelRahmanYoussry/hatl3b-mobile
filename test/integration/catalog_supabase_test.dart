// Runs SupabaseCatalogRepo against a real Supabase. It only reads, so it may
// also run against the cloud dev project:
//   flutter test test/integration --dart-define-from-file=env/local.json
//   flutter test test/integration/catalog_supabase_test.dart --dart-define-from-file=env/dev.json
@Tags(['supabase'])
library;

import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/remote/failure.dart';
import 'package:hatl3ab/core/remote/supabase_config.dart';
import 'package:hatl3ab/core/remote/supabase_gateway.dart';
import 'package:hatl3ab/modules/content/repo/supabase_catalog_repo.dart';
import 'package:supabase/supabase.dart';

T valueOf<T>(Either<Failure, T> result) =>
    result.fold((f) => throw StateError('expected Right, got $f (${f.message})'), (v) => v);

Future<int> _statusOf(String url) async {
  final http = HttpClient();
  try {
    final res = await (await http.getUrl(Uri.parse(url))).close();
    await res.drain<void>();
    return res.statusCode;
  } finally {
    http.close();
  }
}

void main() {
  test('signed out: sections, plays left, preview, packages and settings', () async {
    final client = SupabaseClient(SupabaseConfig.url, SupabaseConfig.publishableKey);
    final repo = SupabaseCatalogRepo(gateway: SupabaseClientGateway(client));

    final sections = valueOf(await repo.getSections());
    expect(sections, isNotEmpty);
    final categories = [for (final s in sections) ...s.categories];
    expect(categories.every((c) => c.name.ar.isNotEmpty), isTrue);

    // Category images (public bucket) are reachable without signing in.
    for (final url in categories.map((c) => c.imageUrl).where((u) => u.isNotEmpty).take(3)) {
      expect(await _statusOf(url), 200, reason: url);
    }

    final plays = valueOf(await repo.getRemainingPlays());
    expect(plays.keys.toSet(), containsAll(categories.map((c) => c.id)));
    expect(plays.values.every((n) => n >= 0), isTrue);

    // The first category that has a "try it" question.
    var previews = 0;
    for (final category in categories) {
      final result = await repo.getPreview(category.id);
      if (result.isLeft()) continue;
      final preview = valueOf(result);
      expect(preview.categoryId, category.id);
      expect(preview.question.text, isNotEmpty);
      expect(preview.answer.text, isNotEmpty);
      for (final url in [preview.question, preview.answer].expand((m) => [m.image, m.video, m.audio]).whereType<String>()) {
        expect(await _statusOf(url), 200, reason: url);
      }
      previews++;
      break;
    }
    expect(previews, 1, reason: 'the seed has preview questions');

    final packages = valueOf(await repo.getPackages());
    expect(packages, isNotEmpty);
    expect(packages.every((p) => p.gamesCount > 0), isTrue);

    final settings = valueOf(await repo.getSettings());
    expect(settings.pointValues, isNotEmpty);
    expect(settings.availableHelpers, contains('ambush'));

    await client.dispose();
  }, skip: SupabaseConfig.isConfigured ? false : 'needs --dart-define-from-file=env/<local|dev>.json');
}
