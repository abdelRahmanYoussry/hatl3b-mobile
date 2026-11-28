import '../models/game_models.dart';

/// Host's verdict on the answer screen.
sealed class AnswerResolution {
  const AnswerResolution();
}

/// Used in `ScoringMode.currentTeamOnly` (and when `bounceBack` is active):
/// the judged team answered correctly.
final class CorrectAnswer extends AnswerResolution {
  const CorrectAnswer();
}

/// Used in `ScoringMode.currentTeamOnly` (and when `bounceBack` is active):
/// the judged team answered incorrectly.
final class WrongAnswer extends AnswerResolution {
  const WrongAnswer();
}

/// Used in `ScoringMode.anyTeam`: awards the question points to [team].
final class AwardToTeam extends AnswerResolution {
  const AwardToTeam(this.team);

  final TeamSide team;
}

/// Used in `ScoringMode.anyTeam`: nobody gets the points (or on `bounceBack`,
/// the bounced-to team loses the points).
final class NoWinner extends AnswerResolution {
  const NoWinner();
}
