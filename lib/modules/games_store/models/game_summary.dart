import 'package:equatable/equatable.dart';

import '../../../core/utils/data_utils.dart';
import '../../game/models/game_status.dart';
import '../../game/models/online_game.dart';

/// One row of "My games" from the backend (no questions).
class GameSummary extends Equatable {
  const GameSummary({
    required this.id,
    required this.name,
    required this.team1Name,
    required this.team2Name,
    required this.team1Score,
    required this.team2Score,
    required this.status,
    required this.isFree,
    required this.createdAt,
    required this.updatedAt,
    this.categoryImages = const [],
    this.playedCount = 0,
    this.cellCount = 0,
  });

  /// Columns read from `public.games`.
  /// With the board's categories (their image) and its cells (played or not).
  static const String columns =
      'id, name, team1_name, team2_name, team1_score, team2_score, status, is_free, created_at, updated_at, '
      'game_categories(position, categories(image_path)), game_questions(played_at)';

  /// [imageUrl] turns a category's `image_path` into a URL (the repo's bucket).
  factory GameSummary.fromJson(Map<String, dynamic> json, {String Function(String path)? imageUrl}) {
    final categories = [
      for (final row in json['game_categories'] is List ? json['game_categories'] as List : const []) validateMap(row),
    ]..sort((a, b) => validateInt(a['position']).compareTo(validateInt(b['position'])));
    final cells = json['game_questions'] is List ? json['game_questions'] as List : const [];
    return GameSummary(
      categoryImages: [
        for (final c in categories)
          switch (validateString(validateMap(c['categories'])['image_path'])) {
            '' => '',
            final path => imageUrl?.call(path) ?? '',
          },
      ],
      playedCount: cells.where((c) => validString(validateMap(c)['played_at'])).length,
      cellCount: cells.length,
      id: validateString(json['id']),
      name: validateString(json['name']),
      team1Name: validateString(json['team1_name']),
      team2Name: validateString(json['team2_name']),
      team1Score: validateInt(json['team1_score']),
      team2Score: validateInt(json['team2_score']),
      status: gameStatusFromBackend(json['status']),
      isFree: validateBool(json['is_free']),
      createdAt: DateTime.tryParse(validateString(json['created_at'])),
      updatedAt: DateTime.tryParse(validateString(json['updated_at'])),
    );
  }

  final String id;
  final String name;
  final String team1Name;
  final String team2Name;
  final int team1Score;
  final int team2Score;
  final GameStatus status;
  final bool isFree;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// The board's category images in board order ('' = no image).
  final List<String> categoryImages;

  /// Questions opened so far, out of [cellCount] (0 when unknown).
  final int playedCount;
  final int cellCount;

  @override
  List<Object?> get props => [
        id,
        name,
        team1Name,
        team2Name,
        team1Score,
        team2Score,
        status,
        isFree,
        createdAt,
        updatedAt,
        categoryImages,
        playedCount,
        cellCount,
      ];
}
