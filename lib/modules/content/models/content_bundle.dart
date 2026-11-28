import 'package:equatable/equatable.dart';

import '../../../core/utils/data_utils.dart';
import 'category.dart';
import 'question.dart';
import 'section.dart';

/// Root container for the offline content catalog (`content.json`).
class ContentBundle extends Equatable {
  const ContentBundle({required this.sections});

  factory ContentBundle.fromJson(Map<String, dynamic> json) {
    return ContentBundle(
      sections: List.unmodifiable(
        validateJsonList(json['sections'], Section.fromJson),
      ),
    );
  }

  final List<Section> sections;

  /// Flattened list of all categories across all sections.
  List<Category> get allCategories => [
        for (final section in sections) ...section.categories,
      ];

  /// Looks up a category by [id], returning `null` if not found.
  Category? categoryById(String id) {
    for (final section in sections) {
      for (final category in section.categories) {
        if (category.id == id) return category;
      }
    }
    return null;
  }

  /// Looks up a question by [id], returning `null` if not found.
  Question? questionById(String id) {
    for (final section in sections) {
      for (final category in section.categories) {
        for (final question in category.questions) {
          if (question.id == id) return question;
        }
      }
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
        'sections': sections.map((s) => s.toJson()).toList(),
      };

  @override
  List<Object?> get props => [sections];
}
