import 'package:equatable/equatable.dart';

import '../../../core/config/game_config.dart';
import '../../../core/utils/data_utils.dart';
import '../../../core/utils/safe_utils.dart';
import 'game_status.dart';
import 'round.dart';

/// Persisted game record containing setup metadata and the active [Round].
class Game extends Equatable {
  Game({
    required this.id,
    required this.name,
    required List<String> categoryIds,
    required this.timerSeconds,
    required this.scoringMode,
    required this.timesPlayed,
    required this.createdAt,
    required this.updatedAt,
    required this.currentRound,
  }) : categoryIds = List.unmodifiable(categoryIds);

  factory Game.fromJson(Map<String, dynamic> json) {
    final catsRaw = json['categoryIds'] is List ? json['categoryIds'] as List : const [];
    return Game(
      id: validateString(json['id']),
      name: validateString(json['name']),
      categoryIds: catsRaw.map((e) => e.toString()).where((e) => e.isNotEmpty).toList(),
      timerSeconds: json['timerSeconds'] == null ? null : validateInt(json['timerSeconds']),
      scoringMode: ScoringMode.values.safeByName(validateString(json['scoringMode'])) ??
          ScoringMode.currentTeamOnly,
      timesPlayed: validateInt(json['timesPlayed'], 1),
      createdAt: DateTime.tryParse(validateString(json['createdAt'])) ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      updatedAt: DateTime.tryParse(validateString(json['updatedAt'])) ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      currentRound: Round.fromJson(validateMap(json['currentRound'])),
    );
  }

  final String id;
  final String name;
  final List<String> categoryIds;

  /// Per-question countdown duration in seconds (`null` = no limit).
  final int? timerSeconds;
  final ScoringMode scoringMode;
  final int timesPlayed;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Round currentRound;

  GameStatus get status => currentRound.status;

  Game copyWith({
    String? name,
    List<String>? categoryIds,
    int? timerSeconds,
    bool clearTimerSeconds = false,
    ScoringMode? scoringMode,
    int? timesPlayed,
    DateTime? updatedAt,
    Round? currentRound,
  }) {
    return Game(
      id: id,
      name: name ?? this.name,
      categoryIds: categoryIds ?? this.categoryIds,
      timerSeconds: clearTimerSeconds ? null : (timerSeconds ?? this.timerSeconds),
      scoringMode: scoringMode ?? this.scoringMode,
      timesPlayed: timesPlayed ?? this.timesPlayed,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      currentRound: currentRound ?? this.currentRound,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'categoryIds': categoryIds,
        'timerSeconds': timerSeconds,
        'scoringMode': scoringMode.name,
        'timesPlayed': timesPlayed,
        'createdAt': createdAt.toUtc().toIso8601String(),
        'updatedAt': updatedAt.toUtc().toIso8601String(),
        'currentRound': currentRound.toJson(),
      };

  @override
  List<Object?> get props => [
        id,
        name,
        categoryIds,
        timerSeconds,
        scoringMode,
        timesPlayed,
        createdAt,
        updatedAt,
        currentRound,
      ];
}
