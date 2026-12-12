import '../localization/gen/loc.dart';

/// «30 نوفمبر» / «30 November», or with the year «30 نوفمبر 2026».
/// Western digits, month names from `loc.months`, the device's local time.
String dateLabel(Loc loc, DateTime date, {bool withYear = false}) {
  final local = date.toLocal();
  final months = loc.months.split(',');
  final month = months.length == 12 ? months[local.month - 1] : '${local.month}';
  return withYear ? '${local.day} $month ${local.year}' : '${local.day} $month';
}
