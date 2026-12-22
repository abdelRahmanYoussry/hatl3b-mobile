import 'package:equatable/equatable.dart';

import '../../../core/config/game_config.dart';
import '../../../core/utils/data_utils.dart';
import '../../content/models/category_mode.dart';
import '../../content/models/localized_text.dart';
import '../../content/models/media_set.dart';
import '../../content/models/preview_question.dart';
import 'game_status.dart';

/// Backend `team_side` (`team1` / `team2`) <-> [TeamSide] (`a` / `b`).
TeamSide? teamSideFromBackend(dynamic value) => switch (validateString(value)) {
  'team1' => TeamSide.a,
  'team2' => TeamSide.b,
  _ => null,
};

String teamSideToBackend(TeamSide side) => side == TeamSide.a ? 'team1' : 'team2';

/// Backend `game_status` (`active` / `finished`) -> [GameStatus].
GameStatus gameStatusFromBackend(dynamic value) =>
    validateString(value) == 'finished' ? GameStatus.finished : GameStatus.inProgress;

List<String> _stringList(dynamic value) =>
    List.unmodifiable(value is List ? value.map((e) => validateString(e)).where((e) => e.isNotEmpty) : const []);

/// A game created on the backend by `start_game` (or reloaded by `get_game`),
/// with all 36 questions and their answers, so it can be played offline.
class OnlineGame extends Equatable {
  const OnlineGame({
    required this.id,
    required this.name,
    required this.team1Name,
    required this.team2Name,
    required this.team1Score,
    required this.team2Score,
    required this.turn,
    required this.status,
    required this.isFree,
    required this.team1Helpers,
    required this.team2Helpers,
    required this.team1UsedHelpers,
    required this.team2UsedHelpers,
    required this.pendingAmbush,
    required this.state,
    required this.replayOf,
    required this.updatedAt,
    required this.categories,
    required this.cells,
  });

  /// Parses the `{game, categories, cells}` payload. [categoryImageUrl] builds
  /// a public image URL; [mediaUrls] maps question media paths to signed URLs.
  factory OnlineGame.fromJson(
    Map<String, dynamic> json, {
    String Function(String path)? categoryImageUrl,
    Map<String, String> mediaUrls = const {},
  }) {
    final game = validateMap(json['game']);
    return OnlineGame(
      id: validateString(game['id']),
      name: validateString(game['name']),
      team1Name: validateString(game['team1_name']),
      team2Name: validateString(game['team2_name']),
      team1Score: validateInt(game['team1_score']),
      team2Score: validateInt(game['team2_score']),
      turn: teamSideFromBackend(game['turn']) ?? TeamSide.a,
      status: gameStatusFromBackend(game['status']),
      isFree: validateBool(game['is_free']),
      team1Helpers: _stringList(game['team1_helpers']),
      team2Helpers: _stringList(game['team2_helpers']),
      team1UsedHelpers: _stringList(game['team1_used_helpers']),
      team2UsedHelpers: _stringList(game['team2_used_helpers']),
      pendingAmbush: teamSideFromBackend(game['pending_ambush']),
      state: Map.unmodifiable(validateMap(game['state'])),
      replayOf: validString(game['replay_of']) ? validateString(game['replay_of']) : null,
      updatedAt: DateTime.tryParse(validateString(game['updated_at'])),
      categories: List.unmodifiable(
        (json['categories'] is List ? json['categories'] as List : const []).map(
          (c) => OnlineGameCategory.fromJson(validateMap(c), imageUrl: categoryImageUrl),
        ),
      ),
      cells: List.unmodifiable(
        (json['cells'] is List ? json['cells'] as List : const []).map(
          (c) => OnlineGameCell.fromJson(validateMap(c), mediaUrls: mediaUrls),
        ),
      ),
    );
  }

  final String id;
  final String name;
  final String team1Name;
  final String team2Name;
  final int team1Score;
  final int team2Score;
  final TeamSide turn;
  final GameStatus status;

  /// True when this game used the account's free game.
  final bool isFree;

  /// Helper ids each team picked (3 each).
  final List<String> team1Helpers;
  final List<String> team2Helpers;
  final List<String> team1UsedHelpers;
  final List<String> team2UsedHelpers;

  /// Team that armed an ambush for its next question, or `null`.
  final TeamSide? pendingAmbush;

  /// The app's own snapshot (players, timer, active question...).
  final Map<String, dynamic> state;

  /// Set when this game came from "Play again".
  final String? replayOf;
  final DateTime? updatedAt;

  /// The 6 categories in board order.
  final List<OnlineGameCategory> categories;

  /// The 36 board cells, by slot.
  final List<OnlineGameCell> cells;

  /// The server's payload again, to keep the questions on the device
  /// (`GameMediaRepo.saveGame`). Read it back with [OnlineGame.fromSaved].
  Map<String, dynamic> toJson() => {
    'game': {
      'id': id,
      'name': name,
      'team1_name': team1Name,
      'team2_name': team2Name,
      'team1_score': team1Score,
      'team2_score': team2Score,
      'turn': teamSideToBackend(turn),
      'status': status == GameStatus.finished ? 'finished' : 'active',
      'is_free': isFree,
      'team1_helpers': team1Helpers,
      'team2_helpers': team2Helpers,
      'team1_used_helpers': team1UsedHelpers,
      'team2_used_helpers': team2UsedHelpers,
      'pending_ambush': pendingAmbush == null ? null : teamSideToBackend(pendingAmbush!),
      'state': state,
      'replay_of': replayOf,
      'updated_at': updatedAt?.toIso8601String(),
    },
    'categories': [for (final c in categories) c.toJson()],
    'cells': [for (final c in cells) c.toJson()],
    'media_urls': {
      for (final c in cells) ...{
        if (c.questionMediaPath.isNotEmpty) c.questionMediaPath: ?c.question.media,
        if (c.answerMediaPath.isNotEmpty) c.answerMediaPath: ?c.answer.media,
      },
    },
  };

  /// A game kept with [toJson].
  factory OnlineGame.fromSaved(Map<String, dynamic> json) => OnlineGame.fromJson(
    json,
    // The full address was kept, not the storage path.
    categoryImageUrl: (url) => url,
    mediaUrls: validateMap(json['media_urls']).map((path, url) => MapEntry(path, validateString(url))),
  );

  /// Same game with other [cells] (e.g. media swapped for downloaded files).
  OnlineGame copyWith({List<OnlineGameCell>? cells}) {
    return OnlineGame(
      id: id,
      name: name,
      team1Name: team1Name,
      team2Name: team2Name,
      team1Score: team1Score,
      team2Score: team2Score,
      turn: turn,
      status: status,
      isFree: isFree,
      team1Helpers: team1Helpers,
      team2Helpers: team2Helpers,
      team1UsedHelpers: team1UsedHelpers,
      team2UsedHelpers: team2UsedHelpers,
      pendingAmbush: pendingAmbush,
      state: state,
      replayOf: replayOf,
      updatedAt: updatedAt,
      categories: categories,
      cells: cells == null ? this.cells : List.unmodifiable(cells),
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    team1Name,
    team2Name,
    team1Score,
    team2Score,
    turn,
    status,
    isFree,
    team1Helpers,
    team2Helpers,
    team1UsedHelpers,
    team2UsedHelpers,
    pendingAmbush,
    state,
    replayOf,
    updatedAt,
    categories,
    cells,
  ];
}

/// One of the 6 categories of an [OnlineGame].
class OnlineGameCategory extends Equatable {
  const OnlineGameCategory({
    required this.id,
    required this.position,
    required this.name,
    required this.imageUrl,
    this.mode = CategoryMode.standard,
  });

  factory OnlineGameCategory.fromJson(Map<String, dynamic> json, {String Function(String path)? imageUrl}) {
    final path = validateString(json['image_path']);
    return OnlineGameCategory(
      id: validateString(json['id']),
      position: validateInt(json['position']),
      name: LocalizedText.fromJson(json, 'name'),
      imageUrl: path.isEmpty || imageUrl == null ? '' : imageUrl(path),
      mode: CategoryMode.fromName(validateString(json['mode'])),
    );
  }

  final String id;
  final int position;
  final LocalizedText name;
  final String imageUrl;

  /// In an acting category the cell's question text is the word to act out.
  final CategoryMode mode;

  Map<String, dynamic> toJson() => {
    'id': id,
    'position': position,
    'name_ar': name.ar,
    'name_franco': name.franco,
    'image_path': imageUrl,
    'mode': mode.name,
  };

  @override
  List<Object?> get props => [id, position, name, imageUrl, mode];
}

/// One board cell of an [OnlineGame]: its question, answer and result.
///
/// [isClosed] / [awardedTo] mean the same as in [BoardCell]: closed with no
/// team = nobody got the points.
class OnlineGameCell extends Equatable {
  const OnlineGameCell({
    required this.slot,
    required this.categoryId,
    required this.points,
    required this.questionId,
    required this.question,
    required this.answer,
    required this.isClosed,
    required this.awardedTo,
    this.questionMediaPath = '',
    this.answerMediaPath = '',
  });

  factory OnlineGameCell.fromJson(Map<String, dynamic> json, {Map<String, String> mediaUrls = const {}}) {
    final answeredBy = validateString(json['answered_by']);
    return OnlineGameCell(
      slot: validateInt(json['slot']),
      categoryId: validateString(json['category_id']),
      points: validateInt(json['value']),
      questionId: validateString(json['question_id']),
      question: mediaSetFromBackend(json, 'question', mediaUrls),
      answer: mediaSetFromBackend(json, 'answer', mediaUrls),
      isClosed: answeredBy.isNotEmpty,
      awardedTo: teamSideFromBackend(answeredBy),
      questionMediaPath: validateString(json['question_media_path']),
      answerMediaPath: validateString(json['answer_media_path']),
    );
  }

  final int slot;
  final String categoryId;
  final int points;
  final String questionId;
  final MediaSet question;
  final MediaSet answer;
  final bool isClosed;
  final TeamSide? awardedTo;

  /// Storage paths of the media (empty when none), used to name downloaded files.
  final String questionMediaPath;
  final String answerMediaPath;

  Map<String, dynamic> toJson() => {
    'slot': slot,
    'category_id': categoryId,
    'value': points,
    'question_id': questionId,
    'question_text': question.text,
    'question_text_franco': question.textFranco,
    'question_media_type': _mediaType(question),
    'question_media_path': questionMediaPath,
    'answer_text': answer.text,
    'answer_text_franco': answer.textFranco,
    'answer_media_type': _mediaType(answer),
    'answer_media_path': answerMediaPath,
    'answered_by': !isClosed ? null : (awardedTo == null ? 'nobody' : teamSideToBackend(awardedTo!)),
  };

  static String _mediaType(MediaSet media) => switch (media) {
    MediaSet(image: _?) => 'image',
    MediaSet(video: _?) => 'video',
    MediaSet(audio: _?) => 'audio',
    _ => 'none',
  };

  OnlineGameCell copyWith({MediaSet? question, MediaSet? answer}) {
    return OnlineGameCell(
      slot: slot,
      categoryId: categoryId,
      points: points,
      questionId: questionId,
      question: question ?? this.question,
      answer: answer ?? this.answer,
      isClosed: isClosed,
      awardedTo: awardedTo,
      questionMediaPath: questionMediaPath,
      answerMediaPath: answerMediaPath,
    );
  }

  @override
  List<Object?> get props => [
    slot,
    categoryId,
    points,
    questionId,
    question,
    answer,
    isClosed,
    awardedTo,
    questionMediaPath,
    answerMediaPath,
  ];
}
