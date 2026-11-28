import 'package:equatable/equatable.dart';

import '../../../core/config/game_config.dart';
import '../../../core/utils/data_utils.dart';
import '../../../core/utils/safe_utils.dart';
import 'player.dart';

/// One of the two competing teams in a round.
class Team extends Equatable {
  Team({
    required this.side,
    required this.name,
    this.score = 0,
    List<Player> players = const [],
    List<HelperId> selectedHelpers = const [],
    Set<HelperId> usedHelpers = const {},
  })  : players = List.unmodifiable(players),
        selectedHelpers = List.unmodifiable(selectedHelpers),
        usedHelpers = Set.unmodifiable(usedHelpers);

  factory Team.fromJson(Map<String, dynamic> json) {
    final side = TeamSide.values.safeByName(validateString(json['side'])) ?? TeamSide.a;
    final selectedRaw = json['selectedHelpers'] is List ? json['selectedHelpers'] as List : const [];
    final usedRaw = json['usedHelpers'] is List ? json['usedHelpers'] as List : const [];
    return Team(
      side: side,
      name: validateString(json['name']),
      score: validateInt(json['score']),
      players: validateJsonList(json['players'], Player.fromJson),
      selectedHelpers: selectedRaw
          .map((e) => HelperId.values.safeByName(e?.toString()))
          .whereType<HelperId>()
          .toList(),
      usedHelpers: usedRaw
          .map((e) => HelperId.values.safeByName(e?.toString()))
          .whereType<HelperId>()
          .toSet(),
    );
  }

  final TeamSide side;
  final String name;
  final int score;
  final List<Player> players;
  final List<HelperId> selectedHelpers;
  final Set<HelperId> usedHelpers;

  /// True if [helper] was selected for this team and has not been used yet.
  bool hasHelperAvailable(HelperId helper) =>
      selectedHelpers.contains(helper) && !usedHelpers.contains(helper);

  Team copyWith({
    String? name,
    int? score,
    List<Player>? players,
    List<HelperId>? selectedHelpers,
    Set<HelperId>? usedHelpers,
  }) {
    return Team(
      side: side,
      name: name ?? this.name,
      score: score ?? this.score,
      players: players ?? this.players,
      selectedHelpers: selectedHelpers ?? this.selectedHelpers,
      usedHelpers: usedHelpers ?? this.usedHelpers,
    );
  }

  Map<String, dynamic> toJson() => {
        'side': side.name,
        'name': name,
        'score': score,
        'players': players.map((p) => p.toJson()).toList(),
        'selectedHelpers': selectedHelpers.map((h) => h.name).toList(),
        'usedHelpers': usedHelpers.map((h) => h.name).toList(),
      };

  @override
  List<Object?> get props => [side, name, score, players, selectedHelpers, usedHelpers];
}
