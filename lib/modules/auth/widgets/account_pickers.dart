import 'package:flutter/material.dart';

import '../../../core/config/account_rules.dart';
import '../../../core/localization/app_locales.dart';
import '../../../core/localization/gen/loc.dart';
import '../../../core/theme/extensions/app_text_styles.dart';
import '../../../core/theme/tokens/app_colors.dart';
import '../../../core/theme/tokens/app_dimens.dart';
import '../../../core/widgets/buttons/app_button.dart';
import '../../../core/widgets/icons/icon_3d.dart';
import '../models/country.dart';

/// The white dialog both pickers share: a title with a close X at the end.
class _PickerDialog extends StatelessWidget {
  const _PickerDialog({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final styles = AppTextStyles.of(context);
    return Dialog(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: AppDimens.space16, vertical: AppDimens.space8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimens.radius24)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: AppDimens.pickerDialogWidth),
        child: Padding(
          padding: EdgeInsets.all(AppDimens.space20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(title, style: styles.h2.copyWith(color: AppColors.textBrand)),
                  ),
                  IconButton(
                    tooltip: Loc.of(context).close,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon3D(Icon3d.close, size: AppDimens.icon32),
                  ),
                ],
              ),
              SizedBox(height: AppDimens.space12),
              Flexible(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

/// «اختار البلد» (Figma A2): search, then flag, name and code; pops the
/// [Country].
class CountryPickerDialog extends StatefulWidget {
  const CountryPickerDialog({super.key, required this.selected});

  /// The dial code now in the field.
  final String selected;

  @override
  State<CountryPickerDialog> createState() => _CountryPickerDialogState();
}

class _CountryPickerDialogState extends State<CountryPickerDialog> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    final franco = Localizations.localeOf(context).isFranco;
    final countries = Country.search(_query);
    final selected = Country.byDialCode(widget.selected);
    return _PickerDialog(
      title: loc.country_title,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            textField: true,
            label: loc.country_search,
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              style: styles.body,
              cursorColor: AppColors.focus,
              decoration: InputDecoration(
                isDense: true,
                hintText: loc.country_search,
                hintStyle: styles.body.copyWith(color: AppColors.textMuted),
                prefixIcon: Padding(
                  padding: EdgeInsetsDirectional.only(start: AppDimens.space16, end: AppDimens.space12),
                  child: Icon3D(Icon3d.search, size: AppDimens.icon24),
                ),
                prefixIconConstraints: const BoxConstraints(),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppDimens.radius16),
                  borderSide: BorderSide(color: AppColors.border, width: AppDimens.borderMedium),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppDimens.radius16),
                  borderSide: BorderSide(color: AppColors.focus, width: AppDimens.focusRing),
                ),
              ),
            ),
          ),
          SizedBox(height: AppDimens.space12),
          Flexible(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: AppDimens.countryListHeight),
              child: ListView.builder(
                itemCount: countries.length,
                itemBuilder: (context, i) {
                  final c = countries[i];
                  final isSelected = identical(c, selected);
                  return Semantics(
                    button: true,
                    selected: isSelected,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppDimens.radius12),
                      onTap: () => Navigator.of(context).pop(c),
                      child: Container(
                        height: AppDimens.pickerRowHeight,
                        padding: EdgeInsetsDirectional.symmetric(horizontal: AppDimens.space12),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.brandSoft : null,
                          borderRadius: BorderRadius.circular(AppDimens.radius12),
                        ),
                        child: Row(
                          children: [
                            Text(c.flag, style: styles.body),
                            SizedBox(width: AppDimens.space12),
                            Expanded(
                              child: Text(
                                c.name.pick(franco: franco),
                                style: (isSelected ? styles.label : styles.body).copyWith(color: AppColors.textPrimary),
                              ),
                            ),
                            Text(
                              c.dialCode,
                              textDirection: TextDirection.ltr,
                              style: styles.caption.copyWith(color: AppColors.textSecondary),
                            ),
                            if (isSelected) ...[
                              SizedBox(width: AppDimens.space8),
                              Icon3D(Icon3d.check, size: AppDimens.icon20),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// «تاريخ ميلادك» (Figma A3): day, month and year wheels; pops the date.
class BirthDatePickerDialog extends StatefulWidget {
  const BirthDatePickerDialog({super.key, this.initial, this.now});

  final DateTime? initial;

  /// For tests.
  final DateTime? now;

  /// Shown when nothing is typed yet.
  static final DateTime fallback = DateTime(2000);

  @override
  State<BirthDatePickerDialog> createState() => _BirthDatePickerDialogState();
}

class _BirthDatePickerDialogState extends State<BirthDatePickerDialog> {
  late final DateTime _today = widget.now ?? DateTime.now();
  late final int _firstYear = AccountRules.minBirthDate.year;
  late int _day = (widget.initial ?? BirthDatePickerDialog.fallback).day;
  late int _month = (widget.initial ?? BirthDatePickerDialog.fallback).month;
  late int _year = (widget.initial ?? BirthDatePickerDialog.fallback).year;

  int get _daysInMonth => DateTime(_year, _month + 1, 0).day;

  DateTime get _value {
    final date = DateTime(_year, _month, _day.clamp(1, _daysInMonth));
    return date.isAfter(_today) ? DateTime(_today.year, _today.month, _today.day) : date;
  }

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    final months = loc.months.split(',');
    return _PickerDialog(
      title: loc.birthday_picker_title,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: AppDimens.pickerItemHeight * 5,
              child: Stack(
                children: [
                  Center(
                    child: Container(
                      height: AppDimens.pickerItemHeight + AppDimens.space8,
                      decoration: BoxDecoration(
                        color: AppColors.brandSoft,
                        borderRadius: BorderRadius.circular(AppDimens.radius12),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: _Wheel(
                          count: 31,
                          initial: _day - 1,
                          label: (i) => '${i + 1}',
                          onChanged: (i) => setState(() => _day = i + 1),
                        ),
                      ),
                      Expanded(
                        child: _Wheel(
                          count: 12,
                          initial: _month - 1,
                          label: (i) => months[i],
                          onChanged: (i) => setState(() => _month = i + 1),
                        ),
                      ),
                      Expanded(
                        child: _Wheel(
                          count: _today.year - _firstYear + 1,
                          initial: _year - _firstYear,
                          label: (i) => '${_firstYear + i}',
                          onChanged: (i) => setState(() => _year = _firstYear + i),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: AppDimens.space12),
            Text(loc.birthday_picker_hint, style: styles.caption.copyWith(color: AppColors.textSecondary)),
            SizedBox(height: AppDimens.space16),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: loc.ok,
                    expand: true,
                    size: AppButtonSize.medium,
                    onPressed: () => Navigator.of(context).pop(_value),
                  ),
                ),
                SizedBox(width: AppDimens.space12),
                Expanded(
                  child: AppButton(
                    label: loc.cancel,
                    variant: AppButtonVariant.soft,
                    size: AppButtonSize.medium,
                    expand: true,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// One picker column: the middle item is bold, the others fade out.
class _Wheel extends StatefulWidget {
  const _Wheel({required this.count, required this.initial, required this.label, required this.onChanged});

  final int count;
  final int initial;
  final String Function(int index) label;
  final ValueChanged<int> onChanged;

  @override
  State<_Wheel> createState() => _WheelState();
}

class _WheelState extends State<_Wheel> {
  late final _controller = FixedExtentScrollController(initialItem: widget.initial);
  late int _selected = widget.initial;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final styles = AppTextStyles.of(context);
    return ListWheelScrollView.useDelegate(
      controller: _controller,
      itemExtent: AppDimens.pickerItemHeight,
      physics: const FixedExtentScrollPhysics(),
      diameterRatio: 3,
      onSelectedItemChanged: (i) {
        setState(() => _selected = i);
        widget.onChanged(i);
      },
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: widget.count,
        builder: (context, i) {
          final selected = i == _selected;
          return Center(
            child: Text(
              widget.label(i),
              style: selected
                  ? styles.h3.copyWith(color: AppColors.textBrand)
                  : styles.caption.copyWith(color: AppColors.textMuted),
            ),
          );
        },
      ),
    );
  }
}
