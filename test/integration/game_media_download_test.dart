// Downloads a real file from Supabase Storage with the same Dio downloader the
// app registers in DI. Read-only, so it may run against the cloud dev project:
//   flutter test test/integration/game_media_download_test.dart --dart-define-from-file=env/dev.json
@Tags(['supabase'])
library;

import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/remote/failure.dart';
import 'package:hatl3ab/core/remote/supabase_config.dart';
import 'package:hatl3ab/core/remote/supabase_gateway.dart';
import 'package:hatl3ab/modules/content/repo/supabase_catalog_repo.dart';
import 'package:hatl3ab/modules/game/models/online_game.dart';
import 'package:hatl3ab/modules/games_store/repo/local_game_media_repo.dart';
import 'package:supabase/supabase.dart' show SupabaseClient;

T valueOf<T>(Either<Failure, T> result) =>
    result.fold((f) => throw StateError('expected Right, got $f (${f.message})'), (v) => v);

void main() {
  test('downloads a real storage file into the game folder', () async {
    final client = SupabaseClient(SupabaseConfig.url, SupabaseConfig.publishableKey);
    final catalog = SupabaseCatalogRepo(gateway: SupabaseClientGateway(client));
    final withImage = [
      for (final section in valueOf(await catalog.getSections())) ...section.categories,
    ].where((c) => c.imageUrl.isNotEmpty).toList();
    if (withImage.isEmpty) {
      markTestSkipped('no category image on this project to download');
      return;
    }
    final url = withImage.first.imageUrl;
    final storagePath = url.split('/category-images/').last;

    final root = await Directory.systemTemp.createTemp('game_media_it');
    try {
      final repo = LocalGameMediaRepo(
        mediaRoot: () async => root.path,
        download: (url, savePath) => Dio().download(url, savePath),
      );
      final game = OnlineGame.fromJson(
        {
          'game': {'id': 'it-game', 'name': 'g', 'team1_name': 'a', 'team2_name': 'b'},
          'cells': [
            {
              'slot': 0,
              'question_text': 'q',
              'question_media_type': 'image',
              'question_media_path': storagePath,
              'answer_text': 'a',
              'answer_media_type': 'none',
            },
          ],
        },
        mediaUrls: {storagePath: url},
      );

      final local = valueOf(await repo.downloadGameMedia(game));
      final path = local.cells.single.question.image!;
      expect(path, startsWith(root.path));

      final head = await Dio().head<void>(url);
      final expected = int.parse(head.headers.value('content-length')!);
      expect(File(path).lengthSync(), expected);
    } finally {
      await root.delete(recursive: true);
      await client.dispose();
    }
  }, skip: SupabaseConfig.isConfigured ? false : 'needs --dart-define-from-file=env/<local|dev>.json');
}
