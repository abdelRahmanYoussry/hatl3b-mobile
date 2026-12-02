import '../models/game_models.dart';

/// Host's verdict on the answer screen: "who gets the points?" (spec v0.3, 3.5)
/// with three choices: team A, team B, or nobody.
sealed class AnswerResolution {
  const AnswerResolution();
}

/// [team] answered correctly and gets the question's points.
///
/// While `bounceBack` is active, only the bounced-to team can be chosen.
final class AwardToTeam extends AnswerResolution {
  const AwardToTeam(this.team);

  final TeamSide team;
}

/// Nobody answered correctly. While `bounceBack` is active, the bounced-to
/// team loses the question's points.
final class NoWinner extends AnswerResolution {
  const NoWinner();
}
