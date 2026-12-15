import 'package:equatable/equatable.dart';

import '../../../core/utils/data_utils.dart';
import 'game_status.dart';
import 'round.dart';

/// Persisted game record containing setup metadata and its [Round].
///
/// "Play again" creates a NEW game (new id, fresh questions, scores from zero)
/// that points back to this one with [replayOf] (spec v0.3, 3.7).
class Game extends Equatable {
  Game({
    required this.id,
    required this.name,
    required List<String> categoryIds,
    required this.createdAt,
    required this.updatedAt,
    required this.currentRound,
    this.replayOf,
    this.isOnline = false,
    this.ownerId,
  }) : categoryIds = List.unmodifiable(categoryIds);

  factory Game.fromJson(Map<String, dynamic> json) {
    final catsRaw = json['categoryIds'] is List ? json['categoryIds'] as List : const [];
    return Game(
      id: validateString(json['id']),
      name: validateString(json['name']),
      categoryIds: catsRaw.map((e) => e.toString()).where((e) => e.isNotEmpty).toList(),
      createdAt: DateTime.tryParse(validateString(json['createdAt'])) ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      updatedAt: DateTime.tryParse(validateString(json['updatedAt'])) ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      currentRound: Round.fromJson(validateMap(json['currentRound'])),
      replayOf: validString(json['replayOf']) ? json['replayOf'].toString() : null,
      isOnline: validateBool(json['isOnline']),
      ownerId: validString(json['ownerId']) ? json['ownerId'].toString() : null,
    );
  }

  /// Same id as the backend game when the game was started online.
  final String id;
  final String name;

  /// The 6 categories in board order.
  final List<String> categoryIds;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Round currentRound;

  /// The finished game this one replays ("Play again"), or `null`.
  final String? replayOf;

  /// True when the game was started on the backend (`start_game`): its
  /// progress is synced with `save_game_progress`. Offline games stay local.
  final bool isOnline;

  /// The account that started an online game (stamped when it is saved on
  /// the device), so a shared device shows each account only its own games.
  /// `null` for offline games and online games saved before this existed.
  final String? ownerId;

  GameStatus get status => currentRound.status;

  Game copyWith({
    String? name,
    List<String>? categoryIds,
    DateTime? updatedAt,
    Round? currentRound,
    String? ownerId,
  }) {
    return Game(
      id: id,
      name: name ?? this.name,
      categoryIds: categoryIds ?? this.categoryIds,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      currentRound: currentRound ?? this.currentRound,
      replayOf: replayOf,
      isOnline: isOnline,
      ownerId: ownerId ?? this.ownerId,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'categoryIds': categoryIds,
        'createdAt': createdAt.toUtc().toIso8601String(),
        'updatedAt': updatedAt.toUtc().toIso8601String(),
        'currentRound': currentRound.toJson(),
        'replayOf': replayOf,
        'isOnline': isOnline,
        'ownerId': ownerId,
      };

  @override
  List<Object?> get props => [id, name, categoryIds, createdAt, updatedAt, currentRound, replayOf, isOnline, ownerId];
}
