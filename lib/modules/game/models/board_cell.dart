import 'package:equatable/equatable.dart';

import '../../../core/config/game_config.dart';
import '../../../core/utils/data_utils.dart';
import '../../../core/utils/safe_utils.dart';

/// A single point cell on the 6×6 board, bound to one question.
class BoardCell extends Equatable {
  const BoardCell({
    required this.id,
    required this.categoryId,
    required this.questionId,
    required this.points,
    required this.slotIndex,
    this.isClosed = false,
    this.awardedTo,
  });

  factory BoardCell.fromJson(Map<String, dynamic> json) {
    return BoardCell(
      id: validateString(json['id']),
      categoryId: validateString(json['categoryId']),
      questionId: validateString(json['questionId']),
      points: validateInt(json['points']),
      slotIndex: validateInt(json['slotIndex']),
      isClosed: validateBool(json['isClosed']),
      awardedTo: TeamSide.values.safeByName(
        validString(json['awardedTo']) ? json['awardedTo'].toString() : null,
      ),
    );
  }

  final String id;
  final String categoryId;
  final String questionId;
  final int points;

  /// Column slot (0 or 1) for duplicate point values in the same category.
  final int slotIndex;
  final bool isClosed;

  /// Team that received points for this cell (`null` if nobody or still open).
  final TeamSide? awardedTo;

  BoardCell copyWith({
    bool? isClosed,
    TeamSide? awardedTo,
    bool clearAwardedTo = false,
  }) {
    return BoardCell(
      id: id,
      categoryId: categoryId,
      questionId: questionId,
      points: points,
      slotIndex: slotIndex,
      isClosed: isClosed ?? this.isClosed,
      awardedTo: clearAwardedTo ? null : (awardedTo ?? this.awardedTo),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'categoryId': categoryId,
        'questionId': questionId,
        'points': points,
        'slotIndex': slotIndex,
        'isClosed': isClosed,
        'awardedTo': awardedTo?.name,
      };

  @override
  List<Object?> get props => [id, categoryId, questionId, points, slotIndex, isClosed, awardedTo];
}
