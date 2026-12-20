import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/localization/gen/loc.dart';
import '../../../core/theme/extensions/app_text_styles.dart';
import '../../../core/theme/tokens/app_colors.dart';
import '../../../core/theme/tokens/app_dimens.dart';
import '../../../core/utils/data_utils.dart';

/// The 6-digit code (Figma A8 `Code`): one box per digit, read left to right
/// in both languages. Typing goes to a hidden field, so paste and the SMS /
/// email code suggestion work.
class CodeInput extends StatefulWidget {
  const CodeInput({
    super.key,
    required this.length,
    required this.onChanged,
    this.onCompleted,
    this.error = false,
    this.disabled = false,
  });

  final int length;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onCompleted;

  /// Red boxes and digits (wrong code).
  final bool error;

  /// Grey empty boxes (expired code).
  final bool disabled;

  @override
  State<CodeInput> createState() => CodeInputState();
}

class CodeInputState extends State<CodeInput> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  /// Empties the boxes (after a new code is sent).
  void clear() {
    _controller.clear();
    widget.onChanged('');
  }

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final styles = AppTextStyles.of(context);
    final loc = Loc.of(context);
    return Stack(
      children: [
        // The real field: invisible, under the boxes.
        Positioned.fill(
          child: Opacity(
            opacity: 0,
            child: TextField(
              controller: _controller,
              focusNode: _focus,
              enabled: !widget.disabled,
              autofocus: true,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              inputFormatters: [
                // Arabic keyboards may type ٠-٩.
                TextInputFormatter.withFunction((_, v) => v.copyWith(text: normalizeDigits(v.text))),
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(widget.length),
              ],
              showCursor: false,
              enableInteractiveSelection: false,
              onChanged: (v) {
                setState(() {});
                widget.onChanged(v);
                if (v.length == widget.length) widget.onCompleted?.call(v);
              },
            ),
          ),
        ),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.disabled ? null : _focus.requestFocus,
          child: Row(
            textDirection: TextDirection.ltr,
            children: [
              for (var i = 0; i < widget.length; i++) ...[
                if (i > 0) SizedBox(width: AppDimens.codeBoxGap),
                Expanded(
                  child: Semantics(
                    label: loc.code_digit(i + 1),
                    child: _Box(
                      digit: i < _controller.text.length ? _controller.text[i] : '',
                      active: _focus.hasFocus && i == _controller.text.length.clamp(0, widget.length - 1),
                      error: widget.error,
                      disabled: widget.disabled,
                      style: styles.h2,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Box extends StatelessWidget {
  const _Box({
    required this.digit,
    required this.active,
    required this.error,
    required this.disabled,
    required this.style,
  });

  final String digit;
  final bool active;
  final bool error;
  final bool disabled;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final color = error ? AppColors.error : (active ? AppColors.focus : AppColors.border);
    final wide = error || active;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      height: AppDimens.codeBox + AppDimens.space8,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: disabled ? AppColors.surfaceVariant : AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radius12),
        border: Border.all(color: color, width: wide ? AppDimens.focusRing : AppDimens.borderMedium),
      ),
      child: digit.isEmpty && active
          ? Container(width: AppDimens.borderMedium, height: AppDimens.icon24, color: AppColors.focus)
          : Text(digit, style: style.copyWith(color: error ? AppColors.error : AppColors.textBrand)),
    );
  }
}
