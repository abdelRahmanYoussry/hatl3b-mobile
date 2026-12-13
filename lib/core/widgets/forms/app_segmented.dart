import 'package:flutter/material.dart';

import '../../theme/extensions/app_text_styles.dart';
import '../../theme/tokens/app_colors.dart';
import '../../theme/tokens/app_dimens.dart';
import '../../theme/tokens/app_fonts.dart';

/// Two (or more) option switch, e.g. the language: «عربي» / Franco (Figma
/// `Segmented`). The first option is at the start (right in Arabic); the
/// selected one is white. Each label uses the font of its own script.
class AppSegmented<T> extends StatelessWidget {
  const AppSegmented({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  /// Value → label, in order.
  final Map<T, String> options;
  final T selected;
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext context) {
    final label = AppTextStyles.of(context).label;
    final gap = AppDimens.space4;
    return Container(
      height: AppDimens.segmentHeight + 2 * gap,
      padding: EdgeInsets.all(gap),
      decoration: BoxDecoration(
        color: AppColors.brandSoft,
        borderRadius: BorderRadius.circular(AppDimens.segmentedRadius),
      ),
      // In a fixed width the segments share it (long labels shrink).
      child: LayoutBuilder(
        builder: (context, box) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, MapEntry(key: value, value: text)) in options.entries.indexed) ...[
              if (i > 0) SizedBox(width: gap),
              if (box.hasBoundedWidth)
                Flexible(child: _segment(label, value, text))
              else
                _segment(label, value, text),
            ],
          ],
        ),
      ),
    );
  }

  Widget _segment(TextStyle label, T value, String text) => Semantics(
        button: true,
        selected: value == selected,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onChanged == null || value == selected ? null : () => onChanged!(value),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            constraints: BoxConstraints(minWidth: AppDimens.segmentMinWidth),
            padding: EdgeInsetsDirectional.symmetric(horizontal: AppDimens.space12),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: value == selected ? AppColors.surface : null,
              borderRadius: BorderRadius.circular(AppDimens.segmentRadius),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                text,
                maxLines: 1,
                style: label.copyWith(
                  fontFamily: AppFonts.bodyForText(text),
                  color: value == selected ? AppColors.textPrimary : AppColors.textSecondary,
                ),
              ),
            ),
          ),
        ),
      );
}
