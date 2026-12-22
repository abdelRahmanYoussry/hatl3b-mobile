/// Waiting for the server after a tap (owner, 22 Dec: every button).
abstract final class WaitRules {
  /// The button shows its spinner when the answer takes longer: on a good
  /// connection nothing flickers.
  static const Duration showLoadingAfter = Duration(milliseconds: 300);

  /// No answer by then counts as no internet, and the button works again.
  static const Duration giveUpAfter = Duration(seconds: 15);
}
