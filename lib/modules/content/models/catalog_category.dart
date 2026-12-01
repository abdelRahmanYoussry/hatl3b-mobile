import 'package:equatable/equatable.dart';

import '../../../core/utils/data_utils.dart';
import 'localized_text.dart';

/// A category as the backend shows it to players: no question bank (the server
/// picks the questions in `start_game`).
class CatalogCategory extends Equatable {
  const CatalogCategory({
    required this.id,
    required this.sectionId,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.sort,
  });

  /// Columns read from `public.categories`.
  static const String columns = 'id, section_id, name_ar, name_en, description_ar, description_en, image_path, sort';

  /// [imageUrl] is resolved by the repo from `image_path` (public bucket).
  factory CatalogCategory.fromJson(Map<String, dynamic> json, {String imageUrl = ''}) {
    return CatalogCategory(
      id: validateString(json['id']),
      sectionId: validateString(json['section_id']),
      name: LocalizedText.fromJson(json, 'name'),
      description: LocalizedText.fromJson(json, 'description'),
      imageUrl: imageUrl,
      sort: validateInt(json['sort']),
    );
  }

  final String id;
  final String sectionId;
  final LocalizedText name;
  final LocalizedText description;

  /// Full image URL, or empty when the category has no image.
  final String imageUrl;
  final int sort;

  @override
  List<Object?> get props => [id, sectionId, name, description, imageUrl, sort];
}
