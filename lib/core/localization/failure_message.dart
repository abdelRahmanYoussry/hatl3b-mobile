import 'package:flutter/widgets.dart';

import '../remote/backend_error.dart';
import '../remote/failure.dart';
import 'gen/loc.dart';

extension FailureMessage on Failure {
  /// Localized text for a failure. Server messages are shown as they come
  /// (the backend already receives the `lang` header).
  String localized(BuildContext context) {
    final loc = Loc.of(context);
    return switch (this) {
      NetworkFailure() => loc.error_network,
      UnauthorizedFailure() => loc.error_unauthorized,
      BackendFailure(:final error) => error.localized(loc),
      ServerFailure(:final message) => message == 'server_error' ? loc.error_server : message,
      UnknownFailure() => loc.error_unknown,
    };
  }
}

extension BackendErrorMessage on BackendError {
  /// Localized text for a Supabase backend error code.
  String localized(Loc loc) {
    return switch (this) {
      BackendError.insufficientBalance => loc.error_backend_insufficient_balance,
      BackendError.categoryExhausted => loc.error_backend_category_exhausted,
      BackendError.notEnoughQuestions => loc.error_backend_not_enough_questions,
      BackendError.invalidCategories => loc.error_backend_invalid_categories,
      BackendError.invalidGameName => loc.error_backend_invalid_game_name,
      BackendError.invalidTeamName => loc.error_backend_invalid_team_name,
      BackendError.invalidHelpers => loc.error_backend_invalid_helpers,
      BackendError.invalidHelperUsage => loc.error_backend_invalid_helper_usage,
      BackendError.invalidReplay => loc.error_backend_invalid_replay,
      BackendError.gameNotFound => loc.error_backend_game_not_found,
      BackendError.gameFinished => loc.error_backend_game_finished,
      BackendError.previewNotFound => loc.error_backend_preview_not_found,
      BackendError.forbidden => loc.error_backend_forbidden,
      BackendError.negativeScoreNotAllowed => loc.error_backend_negative_score_not_allowed,
      BackendError.roomNotFound => loc.error_backend_room_not_found,
      BackendError.roomFull => loc.error_backend_room_full,
      BackendError.teamFull => loc.error_backend_team_full,
      BackendError.roomNotInLobby => loc.error_backend_room_not_in_lobby,
      BackendError.roomTeamsIncomplete => loc.error_backend_room_teams_incomplete,
      BackendError.roomCodeUnavailable => loc.error_backend_room_code_unavailable,
      BackendError.roomGame => loc.error_backend_room_game,
      BackendError.roomNotPlaying => loc.error_backend_room_not_playing,
      BackendError.roomEnded => loc.error_backend_room_ended,
      BackendError.roomPaused => loc.error_backend_room_paused,
      BackendError.roomTeamOffline => loc.error_backend_room_team_offline,
      BackendError.benchOnePlayer => loc.error_backend_bench_one_player,
      BackendError.actingNotOnline => loc.error_backend_acting_not_online,
      BackendError.roomNotFinished => loc.error_backend_room_not_finished,
      BackendError.questionOpen => loc.error_backend_question_open,
      BackendError.noOpenQuestion => loc.error_backend_no_open_question,
      BackendError.cellClosed => loc.error_backend_cell_closed,
      BackendError.answersClosed => loc.error_backend_answers_closed,
      BackendError.invalidAnswers => loc.error_backend_invalid_answers,
      BackendError.notRevealed => loc.error_backend_not_revealed,
      BackendError.invalidVerdict => loc.error_backend_invalid_verdict,
      BackendError.termsNotAccepted => loc.error_backend_terms_not_accepted,
      BackendError.invalidBirthDate => loc.error_backend_invalid_birth_date,
      BackendError.phoneTaken => loc.error_backend_phone_taken,
      BackendError.invalidPhone => loc.error_backend_invalid_phone,
      BackendError.invalidName => loc.error_backend_invalid_name,
      BackendError.purchasePending => loc.error_backend_purchase_pending,
      BackendError.purchaseCanceled => loc.error_backend_purchase_canceled,
      BackendError.purchaseRefunded => loc.error_backend_purchase_refunded,
      BackendError.purchaseNotFound => loc.error_backend_purchase_not_found,
      BackendError.purchaseWrongUser => loc.error_backend_purchase_wrong_user,
      BackendError.wrongApp => loc.error_backend_wrong_app,
      BackendError.unknownProduct => loc.error_backend_unknown_product,
      BackendError.storeUnavailable => loc.error_backend_store_unavailable,
      BackendError.storeNotAvailable => loc.error_backend_store_not_available,
      BackendError.invalidCredentials => loc.error_backend_invalid_credentials,
      BackendError.emailTaken => loc.error_backend_email_taken,
      BackendError.weakPassword => loc.error_backend_weak_password,
      BackendError.invalidEmail => loc.error_backend_invalid_email,
      BackendError.rateLimited => loc.error_backend_rate_limited,
      BackendError.invalidResetCode => loc.error_backend_invalid_reset_code,
      BackendError.samePassword => loc.error_backend_same_password,
      BackendError.signUpFailed => loc.error_backend_sign_up_failed,
      BackendError.other => loc.error_server,
    };
  }
}
