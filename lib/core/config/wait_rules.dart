/// Waiting for the server after a tap (owner, 22 Dec: every button).
abstract final class WaitRules {
  /// The button shows its spinner when the answer takes longer: on a good
  /// connection nothing flickers.
  static const Duration showLoadingAfter = Duration(milliseconds: 300);

  /// No answer by then counts as no internet, and the button works again.
  static const Duration giveUpAfter = Duration(seconds: 15);

  // An online room follows the server by itself, with no tap: a request that
  // hangs must never leave the screen standing still.

  /// A room fetch (or "I'm here") with no answer by then counts as no internet.
  static const Duration fetchGiveUpAfter = Duration(seconds: 8);

  /// The room says the connection is slow when a fetch takes longer.
  static const Duration showSlowAfter = Duration(seconds: 2);

  /// The next try after a fetch that failed.
  static const Duration retryAfter = Duration(seconds: 3);

  /// The question shows without its picture when the link takes longer; the
  /// picture comes with the next try.
  static const Duration mediaLinkGiveUpAfter = Duration(seconds: 4);

  /// Leaving a room does not wait longer: the server notices by itself.
  static const Duration leaveGiveUpAfter = Duration(seconds: 4);
}
