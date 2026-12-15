import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../core/widgets/icons/icon_3d.dart';
import '../../../core/widgets/loading/app_loader.dart';

/// A category's 3D picture: the server image, or a 3D icon (chosen by
/// [index]) when it has none or it fails to load.
class CategoryArt extends StatelessWidget {
  const CategoryArt({super.key, required this.imageUrl, required this.index, required this.size});

  final String imageUrl;
  final int index;
  final double size;

  /// The corner radius as a share of [size].
  static const double cornerRatio = 0.18;

  /// Shown when a category has no image (or it fails to load).
  static const List<Icon3d> fallbackIcons = [
    Icon3d.music,
    Icon3d.language,
    Icon3d.mediaVideo,
    Icon3d.trophy,
    Icon3d.newGameOrange,
    Icon3d.question,
  ];

  @override
  Widget build(BuildContext context) {
    final fallback = Icon3D(fallbackIcons[index % fallbackIcons.length], size: size);
    return SizedBox.square(
      dimension: size,
      child: imageUrl.isEmpty
          ? fallback
          // Rounded corners, so a plain photo (not a transparent 3D picture)
          // still looks tidy on the card.
          : ClipRRect(
              borderRadius: BorderRadius.circular(size * cornerRatio),
              child: CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.contain,
                // The brand loader, shrunk to the picture's size.
                placeholder: (_, _) => const Center(
                  child: FittedBox(fit: BoxFit.scaleDown, child: AppLoader()),
                ),
                errorWidget: (_, _, _) => fallback,
              ),
            ),
    );
  }
}
