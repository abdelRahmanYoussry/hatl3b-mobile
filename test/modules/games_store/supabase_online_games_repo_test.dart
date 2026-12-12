import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/config/game_config.dart';
import 'package:hatl3ab/core/remote/backend_error.dart';
import 'package:hatl3ab/core/remote/failure.dart';
import 'package:hatl3ab/modules/game/models/game_status.dart';
import 'package:hatl3ab/modules/game/models/online_game_requests.dart';
import 'package:hatl3ab/modules/games_store/repo/supabase_online_games_repo.dart';
import 'package:supabase/supabase.dart';

import '../../core/remote/fake_supabase_gateway.dart';

T valueOf<T>(Either<Failure, T> result) => result.getOrElse(() => throw StateError('expected Right'));

BackendError? errorOf<T>(Either<Failure, T> result) =>
    result.fold((f) => f is BackendFailure ? f.error : null, (_) => null);

Map<String, dynamic> cell(int slot, {String? answeredBy, String mediaType = 'none', String? mediaPath}) => {
      'slot': slot,
      'category_id': 'c${slot ~/ 6}',
      'value': 200,
      'question_id': 'q$slot',
      'question_text': 'سؤال $slot',
      'question_media_type': mediaType,
      'question_media_path': mediaPath,
      'answer_text': 'إجابة $slot',
      'answer_media_type': 'none',
      'answer_media_path': null,
      'answered_by': answeredBy,
    };

Map<String, dynamic> payload({String status = 'active', String? pendingAmbush}) => {
      'game': {
        'id': 'g1',
        'name': 'سهرة',
        'team1_name': 'الأهلي',
        'team2_name': 'الزمالك',
        'team1_score': 400,
        'team2_score': -100,
        'turn': 'team2',
        'status': status,
        'is_free': true,
        'team1_helpers': ['callFriend', 'ambush', 'twoAnswers'],
        'team2_helpers': ['benchPlayer', 'bounceBack', 'ambush'],
        'team1_used_helpers': ['ambush'],
        'team2_used_helpers': <String>[],
        'pending_ambush': pendingAmbush,
        'state': {'timer': 60},
        'replay_of': null,
        'updated_at': '2026-12-01T10:00:00Z',
      },
      'categories': [
        {'position': 0, 'id': 'c0', 'name_ar': 'تاريخ', 'name_franco': 'Tare5', 'image_path': 'sheet/c0.png'},
        {'position': 1, 'id': 'c1', 'name_ar': 'رياضة', 'name_franco': null, 'image_path': null},
      ],
      'cells': [
        cell(0, mediaType: 'video', mediaPath: 'sheet/v.mp4'),
        cell(1, answeredBy: 'team1'),
        cell(2, answeredBy: 'nobody'),
        cell(6, answeredBy: 'team2'),
      ],
    };

const startRequest = StartGameRequest(
  categoryIds: ['c0', 'c1', 'c2', 'c3', 'c4', 'c5'],
  name: ' سهرة ',
  team1Name: 'الأهلي',
  team2Name: 'الزمالك',
  team1Helpers: ['callFriend', 'ambush', 'twoAnswers'],
  team2Helpers: ['benchPlayer', 'bounceBack', 'ambush'],
);

void main() {
  late FakeSupabaseGateway gateway;
  late SupabaseOnlineGamesRepo repo;

  setUp(() {
    gateway = FakeSupabaseGateway()..userId = 'u1';
    repo = SupabaseOnlineGamesRepo(gateway: gateway);
  });

  group('startGame', () {
    test('sends the request params and parses the full game', () async {
      gateway.rpcResults['start_game'] = payload(pendingAmbush: 'team1');
      gateway.storageObjects.add('question-media/sheet/v.mp4');

      final game = valueOf(await repo.startGame(startRequest));

      expect(gateway.lastRpcParams, {
        'p_category_ids': ['c0', 'c1', 'c2', 'c3', 'c4', 'c5'],
        'p_name': 'سهرة',
        'p_team1_name': 'الأهلي',
        'p_team2_name': 'الزمالك',
        'p_team1_helpers': ['callFriend', 'ambush', 'twoAnswers'],
        'p_team2_helpers': ['benchPlayer', 'bounceBack', 'ambush'],
        'p_state': <String, dynamic>{},
        'p_replay_of': null,
      });
      expect(game.id, 'g1');
      expect(game.turn, TeamSide.b);
      expect(game.status, GameStatus.inProgress);
      expect(game.isFree, isTrue);
      expect(game.team2Score, -100);
      expect(game.team1UsedHelpers, ['ambush']);
      expect(game.pendingAmbush, TeamSide.a);
      expect(game.state, {'timer': 60});
      expect(game.updatedAt, DateTime.utc(2026, 12, 1, 10));

      expect(game.categories.first.name.pick(franco: true), 'Tare5');
      expect(game.categories.first.imageUrl, 'https://storage.test/public/category-images/sheet/c0.png');
      expect(game.categories.last.imageUrl, isEmpty);
    });

    test('maps cell results and signs media for 24 hours', () async {
      gateway.rpcResults['start_game'] = payload();
      gateway.storageObjects.add('question-media/sheet/v.mp4');

      final cells = valueOf(await repo.startGame(startRequest)).cells;

      expect(cells.first.question.video, 'https://storage.test/signed/question-media/sheet/v.mp4?ttl=86400');
      expect(cells.first.answer.text, 'إجابة 0');
      expect([for (final c in cells) (c.isClosed, c.awardedTo)], [
        (false, null),
        (true, TeamSide.a),
        (true, null),
        (true, TeamSide.b),
      ]);
    });

    test('server errors keep their meaning', () async {
      gateway.nextError = const PostgrestException(message: 'insufficient_balance', code: 'P0001');
      expect(errorOf(await repo.startGame(startRequest)), BackendError.insufficientBalance);
      gateway.nextError = const PostgrestException(message: 'invalid_helpers', code: 'P0001');
      expect(errorOf(await repo.startGame(startRequest)), BackendError.invalidHelpers);
    });
  });

  test('getGame reloads by id', () async {
    gateway.rpcResults['get_game'] = payload(status: 'finished');
    final game = valueOf(await repo.getGame('g1'));
    expect(gateway.lastRpcParams, {'p_game_id': 'g1'});
    expect(game.status, GameStatus.finished);
  });

  group('saveProgress', () {
    test('sends scores, helpers, ambush and cell results in backend terms', () async {
      gateway.rpcResults['save_game_progress'] = '2026-12-01T11:00:00Z';
      const progress = GameProgress(
        gameId: 'g1',
        team1Score: 600,
        team2Score: 0,
        turn: TeamSide.a,
        team1UsedHelpers: ['ambush'],
        team2UsedHelpers: ['bounceBack'],
        pendingAmbush: TeamSide.a,
        cells: [
          CellResult(slot: 3, isClosed: true, awardedTo: TeamSide.b),
          CellResult(slot: 4, isClosed: true),
          CellResult(slot: 5, isClosed: false),
        ],
        finish: true,
      );

      final updatedAt = valueOf(await repo.saveProgress(progress));

      expect(updatedAt, DateTime.utc(2026, 12, 1, 11));
      expect(gateway.lastRpcParams, {
        'p_game_id': 'g1',
        'p_team1_score': 600,
        'p_team2_score': 0,
        'p_turn': 'team1',
        'p_team1_used_helpers': ['ambush'],
        'p_team2_used_helpers': ['bounceBack'],
        'p_pending_ambush': 'team1',
        'p_state': null,
        'p_answers': [
          {'slot': 3, 'answered_by': 'team2'},
          {'slot': 4, 'answered_by': 'nobody'},
          {'slot': 5, 'answered_by': null},
        ],
        'p_finish': true,
      });
    });

    test('a finished game cannot be saved again', () async {
      gateway.nextError = const PostgrestException(message: 'game_finished', code: 'P0001');
      const progress = GameProgress(
        gameId: 'g1',
        team1Score: 0,
        team2Score: 0,
        turn: TeamSide.a,
        team1UsedHelpers: [],
        team2UsedHelpers: [],
      );
      expect(errorOf(await repo.saveProgress(progress)), BackendError.gameFinished);
    });
  });

  group('listMyGames', () {
    test('returns own games newest first', () async {
      gateway.tables['games'] = [
        {'id': 'old', 'user_id': 'u1', 'name': 'قديم', 'status': 'finished', 'updated_at': '2026-11-01T00:00:00Z'},
        {'id': 'new', 'user_id': 'u1', 'name': 'جديد', 'status': 'active', 'updated_at': '2026-12-01T00:00:00Z'},
        {'id': 'other', 'user_id': 'u2', 'name': 'مش بتاعي', 'status': 'active', 'updated_at': '2026-12-02T00:00:00Z'},
      ];
      final games = valueOf(await repo.listMyGames());
      expect(games.map((g) => g.id), ['new', 'old']);
      expect(games.last.status, GameStatus.finished);
    });

    test('reads the board categories in order and the questions played', () async {
      gateway.tables['games'] = [
        {
          'id': 'g1',
          'user_id': 'u1',
          'name': 'جيم',
          'status': 'active',
          'game_categories': [
            {'position': 1, 'categories': {'image_path': 'b.webp'}},
            {'position': 0, 'categories': {'image_path': 'a.webp'}},
            {'position': 2, 'categories': {'image_path': null}},
          ],
          'game_questions': [
            {'played_at': '2026-12-01T00:00:00Z'},
            {'played_at': null},
            {'played_at': null},
          ],
        },
      ];
      final game = valueOf(await repo.listMyGames()).single;
      expect(game.categoryImages, hasLength(3));
      expect(game.categoryImages[0], endsWith('a.webp'));
      expect(game.categoryImages[1], endsWith('b.webp'));
      expect(game.categoryImages[2], '');
      expect((game.playedCount, game.cellCount), (1, 3));
    });

    test('needs a signed-in user', () async {
      gateway.userId = null;
      expect((await repo.listMyGames()).fold((f) => f, (_) => null), isA<UnauthorizedFailure>());
    });
  });

  test('getBalance parses paid and free games', () async {
    gateway.rpcResults['get_balance'] = {'paid_games': 2, 'free_games': 1};
    final balance = valueOf(await repo.getBalance());
    expect(balance.paidGames, 2);
    expect(balance.freeGames, 1);
    expect(balance.total, 3);
  });
}
