import 'package:equatable/equatable.dart';

import '../../../core/config/game_config.dart';
import '../../game/models/online_game.dart';

/// What the create-game flow sends to `create_room` (an online game).
class CreateRoomRequest extends Equatable {
  const CreateRoomRequest({
    required this.categoryIds,
    required this.name,
    required this.team1Name,
    required this.team2Name,
    required this.team1Helpers,
    required this.team2Helpers,
    required this.ownerTeam,
  });

  /// The 6 categories in board order.
  final List<String> categoryIds;
  final String name;
  final String team1Name;
  final String team2Name;

  /// 3 distinct helper ids per team.
  final List<String> team1Helpers;
  final List<String> team2Helpers;

  /// The team the owner plays in.
  final TeamSide ownerTeam;

  Map<String, dynamic> toParams() => {
        'p_category_ids': categoryIds,
        'p_name': name.trim(),
        'p_team1_name': team1Name.trim(),
        'p_team2_name': team2Name.trim(),
        'p_team1_helpers': team1Helpers,
        'p_team2_helpers': team2Helpers,
        'p_team': teamSideToBackend(ownerTeam),
      };

  @override
  List<Object?> get props => [categoryIds, name, team1Name, team2Name, team1Helpers, team2Helpers, ownerTeam];
}
