import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/extensions/app_text_styles.dart';
import '../../theme/tokens/app_colors.dart';
import '../../theme/tokens/app_dimens.dart';
import '../icons/icon_3d.dart';

/// The design's text field (Figma `Input`): a label above, a 48-high field
/// (radius 16, 1.5 border; 2px Electric Violet on focus, 2px red on error)
/// with an optional 3D icon at the start, and a helper or error text below.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.helper,
    this.error,
    this.icon,
    this.small = false,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.onChanged,
    this.onSubmitted,
    this.suffix,
    this.leading,
    this.enabled = true,
    this.focusNode,
    this.inputFormatters,
    this.textDirection,
    this.belowAction,
    this.onFocusLost,
    this.onTap,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;

  /// Shown under the field when there is no [error].
  final String? helper;

  /// Replaces [helper] in red and turns the border red.
  final String? error;
  final Icon3d? icon;

  /// 40 high with a 20 icon (S in Figma).
  final bool small;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// Trailing widget inside the field (e.g. show password).
  final Widget? suffix;

  /// Replaces [icon] with a widget (e.g. the password eye).
  final Widget? leading;
  final bool enabled;
  final FocusNode? focusNode;
  final List<TextInputFormatter>? inputFormatters;

  /// For text that reads left to right in Arabic too (email, phone, dates).
  final TextDirection? textDirection;

  /// A link at the end of the helper / error line (e.g. «ادخل بالإيميل ده»).
  final Widget? belowAction;

  /// The user left the field (forms show its problem from then on).
  final VoidCallback? onFocusLost;

  /// Makes the field a button (no keyboard): the whole field calls this, e.g.
  /// to open a picker.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final styles = AppTextStyles.of(context);
    final radius = BorderRadius.circular(AppDimens.radius16);
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: color, width: width),
    );
    final hasError = error != null && error!.isNotEmpty;
    final below = hasError ? error : helper;
    final height = small ? AppDimens.buttonS : AppDimens.inputHeight;
    final lineHeight = (styles.body.fontSize ?? 14) * (styles.body.height ?? 1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label.isNotEmpty) ...[Text(label, style: styles.label), SizedBox(height: AppDimens.space4)],
        Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onFocusChange: onFocusLost == null ? null : (focused) => focused ? null : onFocusLost!(),
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            inputFormatters: inputFormatters,
            textDirection: textDirection,
            // Left-to-right text (email, phone) still sits by the icon.
            textAlign: Directionality.of(context) == TextDirection.rtl ? TextAlign.right : TextAlign.left,
            enabled: enabled,
            readOnly: onTap != null,
            showCursor: onTap == null,
            onTap: onTap,
            mouseCursor: onTap == null ? null : SystemMouseCursors.click,
            obscureText: obscureText,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            autofillHints: autofillHints,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            style: styles.body,
            cursorColor: AppColors.focus,
            textAlignVertical: TextAlignVertical.center,
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: AppColors.surface,
              hintText: hint,
              hintStyle: styles.body.copyWith(color: AppColors.textMuted),
              constraints: BoxConstraints.tightFor(height: height),
              contentPadding: EdgeInsetsDirectional.symmetric(
                horizontal: AppDimens.space16,
                vertical: (height - lineHeight) / 2,
              ),
              prefixIcon:
                  leading ??
                  (icon == null
                      ? null
                      : Padding(
                          padding: EdgeInsetsDirectional.only(start: AppDimens.space16, end: AppDimens.space12),
                          child: Icon3D(icon!, size: small ? AppDimens.icon20 : AppDimens.icon24),
                        )),
              prefixIconConstraints: const BoxConstraints(),
              suffixIcon: suffix,
              enabledBorder: hasError
                  ? border(AppColors.error, AppDimens.focusRing)
                  : border(AppColors.border, AppDimens.borderMedium),
              disabledBorder: border(AppColors.border, AppDimens.borderMedium),
              focusedBorder: border(hasError ? AppColors.error : AppColors.focus, AppDimens.focusRing),
            ),
          ),
        ),
        if ((below != null && below.isNotEmpty) || belowAction != null) ...[
          SizedBox(height: AppDimens.space4),
          Row(
            children: [
              Expanded(
                child: Text(
                  below ?? '',
                  style: styles.caption.copyWith(color: hasError ? AppColors.error : AppColors.textMuted),
                ),
              ),
              ?belowAction,
            ],
          ),
        ],
      ],
    );
  }
}
