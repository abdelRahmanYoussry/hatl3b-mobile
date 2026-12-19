import 'package:equatable/equatable.dart';

/// What the new-game flow sends to `create_room`. The teams and helpers are
/// set later, in the lobby ([UpdateRoomRequest]).
class CreateRoomRequest extends Equatable {
  const CreateRoomRequest({required this.categoryIds, required this.name});

  /// The 6 categories in board order (no acting categories online).
  final List<String> categoryIds;
  final String name;

  Map<String, dynamic> toParams() => {'p_category_ids': categoryIds, 'p_name': name.trim()};

  @override
  List<Object?> get props => [categoryIds, name];
}

/// The owner's setup in the lobby, for `update_room`. `null` = unchanged.
class UpdateRoomRequest extends Equatable {
  const UpdateRoomRequest({
    this.team1Name,
    this.team2Name,
    this.team1Helpers,
    this.team2Helpers,
    this.name,
    this.categoryIds,
  });

  final String? team1Name;
  final String? team2Name;

  /// 3 distinct helper ids per team.
  final List<String>? team1Helpers;
  final List<String>? team2Helpers;
  final String? name;
  final List<String>? categoryIds;

  Map<String, dynamic> toParams() => {
    'p_team1_name': team1Name?.trim(),
    'p_team2_name': team2Name?.trim(),
    'p_team1_helpers': team1Helpers,
    'p_team2_helpers': team2Helpers,
    'p_name': name?.trim(),
    'p_category_ids': categoryIds,
  };

  @override
  List<Object?> get props => [team1Name, team2Name, team1Helpers, team2Helpers, name, categoryIds];
}
