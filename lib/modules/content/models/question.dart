import 'package:equatable/equatable.dart';

import '../../../core/utils/data_utils.dart';
import 'media_set.dart';

/// A single open-ended trivia question with its answer and point value.
class Question extends Equatable {
  const Question({
    required this.id,
    required this.points,
    required this.question,
    required this.answer,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: validateString(json['id']),
      points: validateInt(json['points']),
      question: MediaSet.fromJson(validateMap(json['question'])),
      answer: MediaSet.fromJson(validateMap(json['answer'])),
    );
  }

  final String id;
  final int points;
  final MediaSet question;
  final MediaSet answer;

  Map<String, dynamic> toJson() => {
        'id': id,
        'points': points,
        'question': question.toJson(),
        'answer': answer.toJson(),
      };

  @override
  List<Object?> get props => [id, points, question, answer];
}
