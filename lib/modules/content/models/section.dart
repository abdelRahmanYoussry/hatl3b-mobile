import 'package:equatable/equatable.dart';

import '../../../core/utils/data_utils.dart';
import 'category.dart';

/// Top-level grouping of categories in the category picker.
class Section extends Equatable {
  const Section({
    required this.id,
    required this.name,
    required this.categories,
  });

  factory Section.fromJson(Map<String, dynamic> json) {
    return Section(
      id: validateString(json['id']),
      name: validateString(json['name']),
      categories: List.unmodifiable(
        validateJsonList(json['categories'], Category.fromJson),
      ),
    );
  }

  final String id;
  final String name;
  final List<Category> categories;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'categories': categories.map((c) => c.toJson()).toList(),
      };

  @override
  List<Object?> get props => [id, name, categories];
}
