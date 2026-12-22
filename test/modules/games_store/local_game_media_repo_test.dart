import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/remote/failure.dart';
import 'package:hatl3ab/modules/game/models/online_game.dart';
import 'package:hatl3ab/modules/games_store/repo/local_game_media_repo.dart';

T valueOf<T>(Either<Failure, T> result) => result.getOrElse(() => throw StateError('expected Right'));

Map<String, dynamic> cell(int slot, {String qType = 'none', String? qPath, String aType = 'none', String? aPath}) => {
  'slot': slot,
  'category_id': 'c0',
  'value': 200,
  'question_id': 'q$slot',
  'question_text': 'سؤال',
  'question_media_type': qType,
  'question_media_path': qPath,
  'answer_text': 'إجابة',
  'answer_media_type': aType,
  'answer_media_path': aPath,
};

/// A game whose media URLs are `https://cdn.test/<path>?token=x`.
OnlineGame gameWith(List<Map<String, dynamic>> cells, {String id = 'game-1'}) {
  final urls = {
    for (final c in cells)
      for (final key in ['question_media_path', 'answer_media_path'])
        if (c[key] != null) c[key] as String: 'https://cdn.test/${c[key]}?token=x',
  };
  return OnlineGame.fromJson({
    'game': {'id': id, 'name': 'g', 'team1_name': 'a', 'team2_name': 'b', 'turn': 'team1', 'status': 'active'},
    'categories': const [],
    'cells': cells,
  }, mediaUrls: urls);
}

void main() {
  late Directory root;
  late List<String> downloaded;
  late Set<String> failing;
  late LocalGameMediaRepo repo;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('game_media_test');
    downloaded = [];
    failing = {};
    repo = LocalGameMediaRepo(
      mediaRoot: () async => root.path,
      download: (url, savePath) async {
        downloaded.add(url);
        if (failing.any(url.contains)) {
          await File(savePath).writeAsString('half');
          throw const SocketException('connection lost');
        }
        await File(savePath).writeAsString('bytes of $url');
      },
    );
  });

  tearDown(() async {
    if (root.existsSync()) await root.delete(recursive: true);
  });

  String folder(String gameId) => '${root.path}${Platform.pathSeparator}game_media${Platform.pathSeparator}$gameId';

  final game = gameWith([
    cell(0, qType: 'image', qPath: 'sheet/aaa.png', aType: 'audio', aPath: 'sheet/bbb.mp3'),
    cell(1, qType: 'video', qPath: 'sheet/ccc.mp4'),
    cell(2), // text only
    cell(3, qType: 'image', qPath: 'sheet/aaa.png'), // same file as cell 0
  ]);

  test('downloads each file once, reports progress and returns local paths', () async {
    final progress = <(int, int)>[];
    final local = valueOf(await repo.downloadGameMedia(game, onProgress: (d, t) => progress.add((d, t))));

    expect(downloaded, hasLength(3));
    expect(progress.first, (0, 3));
    expect(progress.last, (3, 3));

    final cells = local.cells;
    expect(cells[0].question.image, '${folder('game-1')}${Platform.pathSeparator}aaa.png');
    expect(cells[0].answer.audio, endsWith('bbb.mp3'));
    expect(cells[0].answer.image, isNull);
    expect(cells[1].question.video, endsWith('ccc.mp4'));
    expect(cells[2].question.hasMedia, isFalse);
    expect(cells[3].question.image, cells[0].question.image);
    expect(File(cells[1].question.video!).readAsStringSync(), contains('sheet/ccc.mp4'));
    // Text and everything else stay the same.
    expect(cells[0].question.text, 'سؤال');
    expect(local.id, game.id);
  });

  test('keeps the questions, and gives them back with the media on the device', () async {
    expect(valueOf(await repo.loadGame('game-1')), isNull);
    await repo.saveGame(game);
    expect(valueOf(await repo.loadGame('game-1')), game, reason: 'nothing downloaded: the links');

    failing.add('ccc.mp4');
    await repo.downloadGameMedia(game);
    final offline = valueOf(await repo.loadGame('game-1'))!;
    expect(offline.cells[0].question.image, startsWith(root.path));
    expect(offline.cells[0].answer.audio, startsWith(root.path));
    expect(offline.cells[1].question.video, startsWith('https://'));
    expect(offline.cells[2].question.text, 'سؤال');
  });

  test('a damaged file is like none', () async {
    await repo.saveGame(game);
    await File('${folder('game-1')}${Platform.pathSeparator}.game.json').writeAsString('{"game":');
    expect(valueOf(await repo.loadGame('game-1')), isNull);
  });

  test('the same game asked for twice at once downloads each file once', () async {
    final both = await Future.wait([repo.downloadGameMedia(game), repo.downloadGameMedia(game)]);
    expect(downloaded, hasLength(3));
    for (final result in both) {
      expect(valueOf(result).cells[1].question.video, startsWith(root.path));
    }
  });

  test('a failed file keeps its URL, leaves no partial file, and is retried next time', () async {
    failing.add('ccc.mp4');
    final first = valueOf(await repo.downloadGameMedia(game));

    expect(first.cells[1].question.video, 'https://cdn.test/sheet/ccc.mp4?token=x');
    expect(first.cells[0].question.image, startsWith(root.path));
    final files = Directory(folder('game-1')).listSync().map((f) => f.path.split(Platform.pathSeparator).last);
    expect(files.where((f) => f.endsWith('.part')), isEmpty);
    expect(files, isNot(contains('ccc.mp4')));

    failing.clear();
    downloaded.clear();
    final second = valueOf(await repo.downloadGameMedia(game));
    expect(downloaded, ['https://cdn.test/sheet/ccc.mp4?token=x']);
    expect(second.cells[1].question.video, startsWith(root.path));
  });

  test('useDownloadedMedia swaps in existing files without downloading', () async {
    expect(valueOf(await repo.useDownloadedMedia(game)), game);

    await repo.downloadGameMedia(game);
    downloaded.clear();
    final reopened = valueOf(await repo.useDownloadedMedia(game));
    expect(downloaded, isEmpty);
    expect(reopened.cells[1].question.video, startsWith(root.path));
  });

  test('deleteGameMedia removes the game folder only', () async {
    await repo.downloadGameMedia(game);
    await repo.downloadGameMedia(gameWith([cell(0, qType: 'image', qPath: 'sheet/x.png')], id: 'game-2'));

    expect((await repo.deleteGameMedia('game-1')).isRight(), isTrue);
    expect(Directory(folder('game-1')).existsSync(), isFalse);
    expect(Directory(folder('game-2')).existsSync(), isTrue);
    expect((await repo.deleteGameMedia('missing')).isRight(), isTrue);
  });

  test('deleteOldMedia removes games not used for the max age', () async {
    expect(valueOf(await repo.deleteOldMedia()), 0);

    await repo.downloadGameMedia(game);
    await repo.downloadGameMedia(gameWith([cell(0, qType: 'image', qPath: 'sheet/x.png')], id: 'game-2'));
    final oldMarker = File('${folder('game-1')}${Platform.pathSeparator}${LocalGameMediaRepo.lastUsedFileName}');
    oldMarker.setLastModifiedSync(DateTime.now().subtract(const Duration(days: 8)));

    expect(valueOf(await repo.deleteOldMedia()), 1);
    expect(Directory(folder('game-1')).existsSync(), isFalse);
    expect(Directory(folder('game-2')).existsSync(), isTrue);
  });

  test('a game with no media downloads nothing', () async {
    final textOnly = gameWith([cell(0), cell(1)]);
    expect(valueOf(await repo.downloadGameMedia(textOnly)), textOnly);
    expect(downloaded, isEmpty);
  });
}
