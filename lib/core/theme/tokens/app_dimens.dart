import 'package:size_config/size_config.dart';

/// Shared spacing, layout, icon, radius, and tap-target tokens.
///
/// Screens and widgets should reference these tokens instead of raw numbers.
abstract final class AppDimens {
  // Design scale (Figma `space/*`, 4px grid), scaled to the screen.
  static double get space4 => 4.s;
  static double get space8 => 8.s;
  static double get space12 => 12.s;
  static double get space16 => 16.s;
  static double get space20 => 20.s;
  static double get space24 => 24.s;
  static double get space32 => 32.s;
  static double get space40 => 40.s;
  static double get space48 => 48.s;
  static double get space64 => 64.s;

  // Design radii (Figma `radius/*`).
  static double get radius8 => 8.s;
  static double get radius12 => 12.s;
  static double get radius16 => 16.s;
  static double get radius20 => 20.s;
  static double get radius24 => 24.s;
  static const double radiusFull = 999;

  /// Segmented control: outer radius 10, segment radius 6 (as in Figma).
  static double get segmentedRadius => 10.s;
  static double get segmentRadius => 6.s;
  static double get segmentHeight => 36.s;

  /// Toggle switch: 56 x 32 with a 24 knob.
  static double get toggleWidth => 56.s;
  static double get toggleHeight => 32.s;
  static double get toggleKnob => 24.s;

  /// The hard "3D" edge under buttons and cards (Figma `3D/*`: offset 0,4).
  static double get edge3d => 4.s;

  // Button heights: L = main call to action, M = default, S = in game.
  static double get buttonL => 56.s;
  static double get buttonM => 48.s;
  static double get buttonS => 40.s;

  /// Inputs are 48 high.
  static double get inputHeight => 48.s;

  /// Fixed pill / tag heights (Rules: 24 / 32 / 40 / 48).
  static double get pill24 => 24.s;
  static double get pill32 => 32.s;
  static double get pill40 => 40.s;

  /// Dialogs are 400 wide (centered, never bottom sheets).
  static double get dialogWidth => 400.s;

  /// Game top bar height (board, question).
  static double get topBarHeight => 64.s;

  // 3D icon sizes (Rules 6): 16 inside a 32 circle, 24 in buttons / inputs /
  // icon buttons / timer, 32 in banners, 40+ in tiles, 72 in dialogs.
  static double get icon16 => 16.s;
  static double get icon20 => 20.s;
  static double get icon24 => 24.s;
  static double get icon32 => 32.s;
  static double get icon40 => 40.s;
  static double get icon72 => 72.s;

  /// Focus ring width (Figma: 2px Electric Violet).
  static const double focusRing = 2;

  // ---------------------------------------------------------------------------
  // Older names, still used by the current screens.
  // ---------------------------------------------------------------------------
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
