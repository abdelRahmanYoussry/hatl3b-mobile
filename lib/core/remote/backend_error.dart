/// Errors the Supabase backend can return, by their stable code.
///
/// Server codes come from `private.fail('<code>')` in the backend migrations
/// (see hatl3ab-BackEnd/docs/DATABASE.md); auth codes come from Supabase Auth.
/// [phoneTaken], [invalidPhone] and [invalidName] are raised by the app itself
/// (after `is_phone_available` / `AccountRules`).
enum BackendError {
  // ---------- games ----------
  insufficientBalance('insufficient_balance'),
  categoryExhausted('category_exhausted'),
  notEnoughQuestions('not_enough_questions'),
  invalidCategories('invalid_categories'),
  invalidGameName('invalid_game_name'),
  invalidTeamName('invalid_team_name'),
  invalidHelpers('invalid_helpers'),
  invalidHelperUsage('invalid_helper_usage'),
  invalidReplay('invalid_replay'),
  gameNotFound('game_not_found'),
  gameFinished('game_finished'),
  previewNotFound('preview_not_found'),
  forbidden('forbidden'),
  negativeScoreNotAllowed('negative_score_not_allowed'),

  // ---------- online rooms ----------
  roomNotFound('room_not_found'),
  roomFull('room_full'),
  teamFull('team_full'),
  roomNotInLobby('room_not_in_lobby'),
  roomTeamsIncomplete('room_teams_incomplete'),
  roomCodeUnavailable('room_code_unavailable'),
  roomGame('room_game'),
  roomNotPlaying('room_not_playing'),
  roomEnded('room_ended'),
  roomPaused('room_paused'),
  roomTeamOffline('room_team_offline'),
  benchOnePlayer('bench_one_player'),
  actingNotOnline('acting_not_online'),
  roomNotFinished('room_not_finished'),
  questionOpen('question_open'),
  noOpenQuestion('no_open_question'),
  cellClosed('cell_closed'),
  answersClosed('answers_closed'),
  invalidAnswers('invalid_answers'),
  notRevealed('not_revealed'),
  invalidVerdict('invalid_verdict'),

  // ---------- sign-up profile checks ----------
  termsNotAccepted('terms_not_accepted'),
  invalidBirthDate('invalid_birth_date'),
  phoneTaken('phone_taken'),
  invalidPhone('invalid_phone'),
  invalidName('invalid_name'),

  // ---------- purchases (verify-purchase) ----------
  purchasePending('purchase_pending'),
  purchaseCanceled('purchase_canceled'),
  purchaseRefunded('purchase_refunded'),
  purchaseNotFound('purchase_not_found'),
  purchaseWrongUser('purchase_wrong_user'),
  wrongApp('wrong_app'),
  unknownProduct('unknown_product'),
  storeUnavailable('store_unavailable'),

  /// The store is not reachable on this device (raised by the app).
  storeNotAvailable('store_not_available'),

  // ---------- Supabase Auth ----------
  invalidCredentials('invalid_credentials'),
  emailTaken('email_exists'),
  weakPassword('weak_password'),
  invalidEmail('email_address_invalid'),
  rateLimited('over_email_send_rate_limit'),
  invalidResetCode('otp_expired'),
  samePassword('same_password'),

  /// Sign-up failed inside the database trigger. Supabase Auth hides the
  /// trigger's reason, so the app validates the form before signing up.
  signUpFailed('unexpected_failure'),

  /// Any code the app does not know (shown as a generic server error).
  other('');

  const BackendError(this.code);

  final String code;

  static BackendError fromCode(String? code) {
    if (code == null || code.isEmpty) return other;
    return _aliases[code] ?? values.firstWhere((e) => e.code == code, orElse: () => other);
  }

  /// Auth codes that mean the same thing for the user.
  static const _aliases = {
    'user_already_exists': emailTaken,
    'over_request_rate_limit': rateLimited,
    'over_sms_send_rate_limit': rateLimited,
    'email_address_not_authorized': invalidEmail,
    'store_auth_failed': storeUnavailable,
    'store_not_configured': storeUnavailable,
    'product_not_in_store': unknownProduct,
  };
}
