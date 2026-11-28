import 'package:equatable/equatable.dart';

import '../../../core/utils/data_utils.dart';
import 'question.dart';

/// A playable trivia category containing a bank of questions.
class Category extends Equatable {
  const Category({
    required this.id,
    required this.name,
    required this.image,
    required this.description,
    required this.questions,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: validateString(json['id']),
      name: validateString(json['name']),
      image: validateString(json['image']),
      description: validateString(json['description']),
      questions: List.unmodifiable(
        validateJsonList(json['questions'], Question.fromJson),
      ),
    );
  }

  final String id;
  final String name;
  final String image;
  final String description;
  final List<Question> questions;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'image': image,
        'description': description,
        'questions': questions.map((q) => q.toJson()).toList(),
      };

  @override
  List<Object?> get props => [id, name, image, description, questions];
}
