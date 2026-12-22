import 'dart:async';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/cache/cache_helper.dart';
import 'package:hatl3ab/core/config/game_config.dart';
import 'package:hatl3ab/core/remote/failure.dart';
import 'package:hatl3ab/modules/game/bloc/local_game_cubit.dart';
import 'package:hatl3ab/modules/game/engine/answer_resolution.dart';
import 'package:hatl3ab/modules/game/engine/game_engine.dart';
import 'package:hatl3ab/modules/game/models/online_game.dart';
import 'package:hatl3ab/modules/games_store/game_saver.dart';
import 'package:hatl3ab/modules/games_store/repo/game_media_repo.dart';
import 'package:hatl3ab/modules/games_store/repo/local_game_media_repo.dart';
import 'package:hatl3ab/modules/games_store/repo/local_games_repo.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../create_game/new_game_cubit_test.dart' show FakeOnlineGamesRepo;
import 'game_test_kit.dart';
import 'online_game_mapper_test.dart' show serverPayload;

void main() {
  late LocalGamesRepo gamesRepo;
  late CacheHelper cache;
  late LocalGameCubit cubit;

  LocalGameCubit build({FakeOnlineGamesRepo? online, GameMediaRepo? media}) => LocalGameCubit(
    gamesRepo: gamesRepo,
    contentRepo: FakeContentRepo(gameBundle()),
    engine: GameEngine(config: GameConfig()),
    saver: GameSaver(gamesRepo: gamesRepo, cacheHelper: cache, onlineGamesRepo: online),
    onlineGamesRepo: online,
    mediaRepo: media,
    tickEvery: const Duration(days: 1),
  );

  BoardCell cellOf(String categoryId, int points) =>
      cubit.state.round!.cells.firstWhere((c) => c.categoryId == categoryId && c.points == points && !c.isClosed);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    cache = CacheHelper(await SharedPreferences.getInstance());
    gamesRepo = LocalGamesRepo(cacheHelper: cache);
    cubit = build();
  });

  tearDown(() => cubit.close());

  test('loads a local game with its questions from the device content', () async {
    await saveLocalGame(gamesRepo);
    await cubit.load('g1');
    expect(cubit.state.isLoaded, isTrue);
    expect(cubit.state.content!.category('c0')!.name.ar, 'فئة 0');
    expect(cubit.state.turn, TeamSide.a);
    expect(cubit.state.active, isNull);
  });

  test('a missing game fails', () async {
    await cubit.load('nope');
    expect(cubit.state.game.failure, isNotNull);
    expect(cubit.state.isLoaded, isFalse);
  });

  test('loads an online game and its content from the server', () async {
    final online = FakeOnlineGamesRepo();
    await cubit.close();
    cubit = build(online: online);
    final id = OnlineGame.fromJson(serverPayload()).id;
    await cubit.load(id);
    expect(cubit.state.isLoaded, isTrue);
    expect(cubit.state.game.data!.id, id);
    expect(cubit.state.content!.categories, isNotEmpty);
  });

  test('an online step that misses the server marks the board offline until one gets through', () async {
    final online = FakeOnlineGamesRepo()..saveResult = const Left(NetworkFailure());
    await cubit.close();
    cubit = build(online: online);
    await cubit.load(OnlineGame.fromJson(serverPayload()).id);
    expect(cubit.state.offline, isFalse);
    cubit.selectCell(cubit.state.round!.cells.firstWhere((c) => !c.isClosed).id);
    expect(cubit.state.active, isNotNull);
    expect(cubit.state.game.data!.isOnline, isTrue);
    await pumpEventQueue();
    expect(cubit.state.offline, isTrue);
    online.saveResult = Right(DateTime.utc(2026, 12, 13));
    cubit.showAnswer();
    cubit.award(const NoWinner());
    await pumpEventQueue();
    expect(cubit.state.offline, isFalse);
  });

  group('without internet', () {
    late Directory root;
    late FakeOnlineGamesRepo online;
    late GameMediaRepo media;
    late Completer<void> network;
    late int asked;
    late int downloaded;

    /// The server's game; every question has an image.
    OnlineGame server() {
      final payload = serverPayload();
      final urls = <String, String>{};
      for (final cell in (payload['cells'] as List).cast<Map<String, dynamic>>()) {
        final path = 'sheet/${cell['slot']}.png';
        cell['question_media_type'] = 'image';
        cell['question_media_path'] = path;
        urls[path] = 'https://cdn.test/$path';
      }
      return OnlineGame.fromJson(payload, mediaUrls: urls);
    }

    String imageOf(BoardCell cell) => cubit.state.content!.question(cell.questionId)!.question.image!;

    /// Waits for real files, however slow the machine is.
    Future<void> until(FutureOr<bool> Function() done) async {
      for (var i = 0; i < 500 && !await done(); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      expect(await done(), isTrue, reason: 'it never happened');
    }

    bool allOnDevice() => cubit.state.round!.cells.every((c) => imageOf(c).startsWith(root.path));

    Future<void> reopen() async {
      // The step is on the device: closing the app keeps the game.
      await cubit.save();
      await cubit.close();
      cubit = build(online: online, media: media);
      await cubit.load(server().id);
    }

    setUp(() async {
      root = await Directory.systemTemp.createTemp('offline_play_test');
      network = Completer<void>()..complete();
      asked = downloaded = 0;
      media = LocalGameMediaRepo(
        mediaRoot: () async => root.path,
        download: (url, path) async {
          asked++;
          await network.future;
          await File(path).writeAsString(url);
          downloaded++;
        },
      );
      online = FakeOnlineGamesRepo()..startResult = Right(server());
      await cubit.close();
      cubit = build(online: online, media: media);
    });

    tearDown(() async {
      await cubit.close();
      if (root.existsSync()) await root.delete(recursive: true);
    });

    test('a game opened once opens again with its questions and images', () async {
      await cubit.load(server().id);
      await until(allOnDevice);
      online.startResult = const Left(NetworkFailure());
      await reopen();
      expect(cubit.state.isLoaded, isTrue);
      expect(cubit.state.game.failure, isNull);
      for (final cell in cubit.state.round!.cells) {
        expect(File(imageOf(cell)).existsSync(), isTrue);
      }
    });

    test('the open question keeps its media while the rest downloads', () async {
      network = Completer<void>();
      await cubit.load(server().id);
      final cell = cubit.state.round!.cells.firstWhere((c) => !c.isClosed);
      cubit.selectCell(cell.id);
      network.complete();
      await until(() => downloaded == 36);
      expect(imageOf(cell), startsWith('https://'));
      cubit.backToBoard();
      await until(allOnDevice);
    });

    test('media that did not download is tried again once a step reaches the server', () async {
      network = Completer<void>()..completeError(const SocketException('down'));
      network.future.ignore();
      await cubit.load(server().id);
      await until(() => asked == 36);
      expect(allOnDevice(), isFalse);
      network = Completer<void>()..complete();
      await Future<void>.delayed(const Duration(milliseconds: 200));
      cubit.adjustScore(TeamSide.a, 1);
      await until(allOnDevice);
    });

    test('the end of the game frees its space', () async {
      await cubit.load(server().id);
      await until(allOnDevice);
      cubit.endGame();
      // Its folder is gone, not only the questions in it.
      await until(() => !Directory('${root.path}/${LocalGameMediaRepo.folderName}/${server().id}').existsSync());
    });
  });

  test('a question counts up, shows the answer, awards the points and passes the turn', () async {
    await saveLocalGame(gamesRepo);
    await cubit.load('g1');
    cubit.selectCell(cellOf('c0', 400).id);
    expect(cubit.state.active!.points, 400);
    cubit.tick();
    cubit.tick();
    expect(cubit.state.active!.elapsedSeconds, 2);
    cubit.showAnswer();
    expect(cubit.state.answerShown, isTrue);
    cubit.backToQuestion();
    expect(cubit.state.answerShown, isFalse);
    cubit.award(const AwardToTeam(TeamSide.a));
    expect(cubit.state.active, isNull);
    expect(cubit.state.round!.teamA.score, 400);
    expect(cubit.state.turn, TeamSide.b);
    expect((await gamesRepo.loadGame('g1')).getOrElse(() => null)!.currentRound.teamA.score, 400);
  });

  test('back to the board leaves the cell open, the turn and the scores as they were', () async {
    await saveLocalGame(gamesRepo);
    await cubit.load('g1');
    final cell = cellOf('c0', 400);
    cubit.selectCell(cell.id);
    cubit.useHelper(HelperId.twoAnswers);
    cubit.backToBoard();
    expect(cubit.state.active, isNull);
    expect(cubit.state.turn, TeamSide.a);
    expect(cubit.state.round!.teamA.score, 0);
    expect(cubit.state.round!.cellById(cell.id)!.isClosed, isFalse);
    expect(cubit.state.round!.teamA.usedHelpers, {HelperId.twoAnswers}, reason: 'a used helper stays used');
    cubit.selectCell(cell.id);
    expect(cubit.state.active!.cellId, cell.id, reason: 'the same cell opens again');
  });

  test('back to the board uses up an armed ambush', () async {
    await saveLocalGame(gamesRepo);
    await cubit.load('g1');
    cubit.armAmbush();
    cubit.selectCell(cellOf('c0', 400).id);
    cubit.backToBoard();
    expect(cubit.state.round!.pendingAmbush, isNull);
    expect(cubit.state.canUse(HelperId.ambush), isFalse);
  });

  test('no way back to the board once the answer was seen, even after reopening the game', () async {
    await saveLocalGame(gamesRepo);
    await cubit.load('g1');
    cubit.selectCell(cellOf('c0', 400).id);
    cubit.showAnswer();
    cubit.backToQuestion();
    cubit.backToBoard();
    expect(cubit.state.active, isNotNull);
    await pumpEventQueue();
    await cubit.close();
    cubit = build();
    await cubit.load('g1');
    expect(cubit.state.active!.answerRevealed, isTrue);
    cubit.backToBoard();
    expect(cubit.state.active, isNotNull);
  });

  test('± moves a score by one step', () async {
    await saveLocalGame(gamesRepo);
    await cubit.load('g1');
    cubit.adjustScore(TeamSide.b, -1);
    expect(cubit.state.round!.teamB.score, -GameConfig().scoreStep);
  });

  test('call friend pauses the question until the friend countdown is over', () async {
    await saveLocalGame(gamesRepo);
    await cubit.load('g1');
    cubit.selectCell(cellOf('c1', 200).id);
    expect(cubit.state.canUse(HelperId.callFriend), isTrue);
    expect(cubit.useHelper(HelperId.callFriend), isTrue);
    final total = cubit.state.active!.callFriendRemainingSeconds!;
    cubit.tick();
    expect(cubit.state.active!.callFriendRemainingSeconds, total, reason: 'waits for «ابدأ»');
    cubit.startCallFriend();
    cubit.tick();
    expect(cubit.state.active!.callFriendRemainingSeconds, total - 1);
    expect(cubit.state.active!.elapsedSeconds, 0);
    cubit.endCallFriend();
    expect(cubit.state.active!.isCallFriendActive, isFalse);
    cubit.tick();
    expect(cubit.state.active!.elapsedSeconds, 1);
    expect(cubit.state.canUse(HelperId.callFriend), isFalse);
  });

  test('the ambush is armed on the board and the other team loses the same points', () async {
    await saveLocalGame(gamesRepo);
    await cubit.load('g1');
    expect(cubit.state.canUse(HelperId.ambush), isTrue);
    expect(cubit.armAmbush(), isTrue);
    expect(cubit.state.round!.pendingAmbush, TeamSide.a);
    cubit.selectCell(cellOf('c2', 600).id);
    expect(cubit.state.active!.ambushBy, TeamSide.a);
    expect(cubit.state.canUse(HelperId.ambush), isFalse);
    cubit.award(const AwardToTeam(TeamSide.a));
    expect(cubit.state.round!.teamA.score, 600);
    expect(cubit.state.round!.teamB.score, -600);
  });

  test('an acting question waits for the actor before the timer runs', () async {
    await saveLocalGame(gamesRepo);
    await cubit.load('g1');
    cubit.selectCell(cellOf('c5', 200).id);
    expect(cubit.state.isActing, isTrue);
    cubit.tick();
    expect(cubit.state.active!.elapsedSeconds, 0);
    cubit.actorReady();
    cubit.tick();
    expect(cubit.state.active!.elapsedSeconds, 1);
  });

  test('ending the game finishes it', () async {
    await saveLocalGame(gamesRepo);
    await cubit.load('g1');
    cubit.endGame();
    expect(cubit.state.isFinished, isTrue);
  });
}
