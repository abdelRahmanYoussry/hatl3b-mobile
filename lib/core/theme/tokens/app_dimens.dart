import 'package:size_config/size_config.dart';

/// Shared spacing, layout, icon, radius, and tap-target tokens.
///
/// Screens and widgets should reference these tokens instead of raw numbers.
abstract final class AppDimens {
  // Spacing scale
  static double get spaceXXS => 4.s;
  static double get spaceXS => 8.s;
  static double get spaceS => 12.s;
  static double get spaceM => 16.s;
  static double get spaceL => 24.s;
  static double get spaceXL => 32.s;

  // Controls & touch targets
  static const double minTapTarget = 44;
  static double get buttonHeight => 54.h;
  static double get buttonHeightLarge => 56.h;
  static double get appBarHeight => 56.h;

  // Radii
  static double get radiusS => 8.s;
  static double get radiusM => 16.s;
  static double get radiusL => 24.s;

  // Borders
  static const double borderThin = 1;
  static const double borderMedium = 1.5;
  static const double borderSelected = 3;

  // Icons
  static double get iconS => 18.s;
  static double get iconM => 22.s;
  static double get iconL => 38.s;

  // Responsive layout bounds
  static const double tabletContentMaxWidth = 960;
  static const double tabletFormMaxWidth = 520;
  static const double tabletActionMaxWidth = 480;
  static const double tabletPagePaddingH = 32;
  static const double phonePagePaddingH = 16;

  // Category grid layout
  static const int phoneCategoryColumns = 2;
  static const int tabletCategoryColumns = 4;
  static const double phoneCategoryAspect = 0.88;
  static const double tabletCategoryAspect = 0.95;
}
