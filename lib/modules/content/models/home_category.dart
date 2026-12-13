import 'package:equatable/equatable.dart';

import '../../../core/utils/data_utils.dart';
import 'category_mode.dart';
import 'localized_text.dart';

/// A category card in the home carousel (`home_categories` RPC).
///
/// The server picks the cards: the categories the client chose in the sheet
/// («ترتيب في الرئيسية») come first, then the newest fill the rest.
class HomeCategory extends Equatable {
  const HomeCategory({
    required this.id,
    required this.sectionId,
    required this.name,
    required this.imageUrl,
    this.mode = CategoryMode.standard,
    this.homeSort,
    this.isNew = false,
  });

  /// [imageUrl] is resolved by the repo from `image_path` (public bucket).
  factory HomeCategory.fromJson(Map<String, dynamic> json, {String imageUrl = ''}) {
    final sort = json['home_sort'];
    return HomeCategory(
      id: validateString(json['id']),
      sectionId: validateString(json['section_id']),
      name: LocalizedText.fromJson(json, 'name'),
      imageUrl: imageUrl,
      mode: CategoryMode.fromName(validateString(json['mode'])),
      homeSort: sort == null ? null : validateInt(sort),
      isNew: validateBool(json['is_new']),
    );
  }

  /// A card saved on the device by [toJson] (the home shows the last cards
  /// at once, before the server answers).
  factory HomeCategory.fromCache(Map<String, dynamic> json) =>
      HomeCategory.fromJson(json, imageUrl: validateString(json['image_url']));

  Map<String, dynamic> toJson() => {
    'id': id,
    'section_id': sectionId,
    'name_ar': name.ar,
    'name_franco': name.franco,
    'image_url': imageUrl,
    'mode': mode.name,
    'home_sort': homeSort,
    'is_new': isNew,
  };

  final String id;
  final String sectionId;
  final LocalizedText name;

  /// Full image URL, or empty when the category has no image.
  final String imageUrl;
  final CategoryMode mode;

  /// The place the client chose in the sheet, or null when the server filled
  /// the card with a new category.
  final int? homeSort;

  /// Added in the last `new_category_days` days: show the «جديد» badge.
  final bool isNew;

  @override
  List<Object?> get props => [id, sectionId, name, imageUrl, mode, homeSort, isNew];
}
