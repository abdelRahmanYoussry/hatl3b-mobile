import 'package:equatable/equatable.dart';

import '../../../core/utils/data_utils.dart';
import 'media_set.dart';

/// The fixed "try it" question of a category (`get_preview`), with its answer.
class PreviewQuestion extends Equatable {
  const PreviewQuestion({
    required this.id,
    required this.categoryId,
    required this.question,
    required this.answer,
  });

  /// [mediaUrls] maps a storage path to its signed URL (resolved by the repo).
  factory PreviewQuestion.fromJson(Map<String, dynamic> json, {Map<String, String> mediaUrls = const {}}) {
    return PreviewQuestion(
      id: validateString(json['question_id']),
      categoryId: validateString(json['category_id']),
      question: mediaSetFromBackend(json, 'question', mediaUrls),
      answer: mediaSetFromBackend(json, 'answer', mediaUrls),
    );
  }

  final String id;
  final String categoryId;
  final MediaSet question;
  final MediaSet answer;

  @override
  List<Object?> get props => [id, categoryId, question, answer];
}

/// Builds a [MediaSet] from the backend's `<prefix>_text`, `<prefix>_text_franco`,
/// `<prefix>_media_type` and `<prefix>_media_path`, using the signed URL from [mediaUrls].
MediaSet mediaSetFromBackend(Map<String, dynamic> json, String prefix, Map<String, String> mediaUrls) {
  final path = validateString(json['${prefix}_media_path']);
  final url = mediaUrls[path];
  final type = validateString(json['${prefix}_media_type']);
  return MediaSet(
    text: validateString(json['${prefix}_text']),
    textFranco: validateString(json['${prefix}_text_franco']),
    image: type == 'image' ? url : null,
    video: type == 'video' ? url : null,
    audio: type == 'audio' ? url : null,
  );
}

/// Storage paths of the question and answer media in a backend question row.
List<String> mediaPathsOf(Map<String, dynamic> json) => [
      for (final prefix in const ['question', 'answer'])
        if (validString(json['${prefix}_media_path'])) validateString(json['${prefix}_media_path']),
    ];
