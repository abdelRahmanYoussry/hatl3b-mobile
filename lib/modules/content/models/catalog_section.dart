import 'package:equatable/equatable.dart';

import '../../../core/utils/data_utils.dart';
import 'catalog_category.dart';
import 'localized_text.dart';

/// A section of the category picker with its active categories, from the backend.
class CatalogSection extends Equatable {
  const CatalogSection({
    required this.id,
    required this.name,
    required this.sort,
    required this.categories,
  });

  /// Columns read from `public.sections`.
  static const String columns = 'id, name_ar, name_franco, sort';

  factory CatalogSection.fromJson(Map<String, dynamic> json, {List<CatalogCategory> categories = const []}) {
    return CatalogSection(
      id: validateString(json['id']),
      name: LocalizedText.fromJson(json, 'name'),
      sort: validateInt(json['sort']),
      categories: List.unmodifiable(categories),
    );
  }

  final String id;
  final LocalizedText name;
  final int sort;
  final List<CatalogCategory> categories;

  @override
  List<Object?> get props => [id, name, sort, categories];
}
