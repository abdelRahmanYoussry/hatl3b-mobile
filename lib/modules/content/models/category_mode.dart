/// How a category is played (`public.category_mode` on the backend).
///
/// The names match the backend values exactly.
enum CategoryMode {
  /// Normal questions: the host reads the question and reveals the answer.
  standard,

  /// Every question is a word one player acts out. The word (the question
  /// text) is shown to that player only, as a QR code they scan.
  acting;

  /// Unknown or missing values fall back to [standard].
  static CategoryMode fromName(String? name) => values.asNameMap()[name] ?? standard;

  bool get isActing => this == acting;
}
