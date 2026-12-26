import 'package:size_config/size_config.dart';

/// Shared spacing, layout, icon, radius, and tap-target tokens.
///
/// Screens and widgets should reference these tokens instead of raw numbers.
abstract final class AppDimens {
  /// What can't be tapped now is faded to this.
  static const double disabledOpacity = .4;

  /// The page's cover while leaving waits for the server.
  static const double busyScrimOpacity = .7;

  /// The scoreboard's helpers: once used, and while it is the other team's turn.
  static const double helperUsedOpacity = .35;
  static const double helperWaitingOpacity = .6;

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
  static double get segmentMinWidth => 94.s;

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

  // Full-screen states (Figma `SYS · No internet`, `Loading`).
  static double get stateIcon => 112.s;
  static double get stateTextWidth => 420.s;
  static double get stateButtonWidth => 240.s;
  static double get loaderDot => 28.s;
  static double get loaderGap => 14.s;

  /// How high a loader dot jumps (46 - 28 in Figma).
  static double get loaderHop => 18.s;
  static double get loaderText => 22.s;

  // Settings (Figma `S08`).
  /// The account card on the end side.
  static double get settingsCardWidth => 300.s;

  /// The Arabic / Franco switch in the language row.
  static double get settingsLanguageWidth => 200.s;

  /// The step number circle in How to play.
  static double get howToPlayBadge => 28.s;

  /// «إزاي تلعب»: the steps card, wide enough for every step on one line.
  static double get howToPlayStepsWidth => 340.s;

  // Home (Figma `Home Banner`).
  /// The column with the logo and the home buttons.
  static double get homeActionsWidth => 320.s;

  /// The tilted logo: its box and the image width.
  static double get homeLogoBoxWidth => 217.s;
  static double get homeLogoBoxHeight => 153.s;
  static double get homeLogoWidth => 208.s;

  /// The category wheel's height (its 420 x 320 scene is scaled to it).
  static double get homeStageHeight => 320.s;

  // Account pages (Figma `UI · Account`).
  static double get accountCardWidth => 372.s;
  static double get accountMascot => 128.s;
  static double get accountBubbleMaxWidth => 300.s;
  static double get bubbleTail => 16.s;
  static double get stepBarHeight => 8.s;
  static double get stepBarGap => 6.s;
  static double get codeBox => 48.s;
  static double get codeBoxGap => 8.s;
  static double get checkbox => 20.s;
  static double get pickerDialogWidth => 400.s;
  static double get pickerItemHeight => 32.s;
  static double get pickerRowHeight => 44.s;
  static double get countryListHeight => 200.s;
  static double get welcomeIcon => 96.s;
  static double get welcomeButtonWidth => 300.s;
  static double get gateLogoWidth => 146.s;

  // New game (Figma S02).
  static double get newGameRailWidth => 72.s;
  static double get newGameRailSlot => 40.s;
  static double get newGameSlotBadge => 16.s;
  static double get newGameSectionIcon => 28.s;
  static double get categoryCardWidth => 152.s;
  static double get categoryCardHeight => 162.s;
  static double get categoryCardImage => 77.s;

  /// How far the 3D image rises above the card.
  static double get categoryCardImageRise => 33.s;
  static double get categoryCardBorder => 3.5.s;
  static double get categoryTryIcon => 15.s;
  static double get helperTileHeight => 64.s;

  /// Setup step 2 (Figma `Team` cards): the card padding and corner, the
  /// helper tile corner, and the gap between the name row and the tiles.
  static double get teamCardPadding => 14.s;
  static double get helperTileRadius => 14.s;
  static double get teamCardGap => 24.s;

  /// The check on a picked helper tile.
  static double get helperCheck => 18.s;
  static double get trialDialogWidth => 636.s;
  static double get trialCategoryWidth => 148.s;
  static double get splitDialogWidth => 476.s;
  static double get splitAvatar => 48.s;

  // Gameplay (Figma S03–S06).
  /// The scoreboard (716 x 88): 8 around the two team boxes (272 x 72), with
  /// 156 between them.
  static double get scoreboardMinWidth => 716.s;
  static double get scoreboardHeight => 88.s;
  static double get teamBoxWidth => 272.s;

  /// Kept free at the top of a team box, under its tag or its face.
  static double get teamBoxTopInset => 16.s;

  /// The team's face on the edge of its box, and in the turn tag.
  static double get teamFace => 32.s;
  static double get teamFaceIcon => 26.s;
  static double get turnTagFace => 20.s;
  static double get turnTagFaceIcon => 18.s;

  /// A longer team name is cut in the turn tag.
  static double get turnTagNameWidth => 160.s;
  static double get teamAvatarBorder => 3.s;
  static double get scoreBoxWidth => 64.s;
  static double get scoreSize => 28.s;

  /// How far the X of a used helper hangs out of its circle.
  static double get helperUsedMarkOverhang => 4.s;
  static double get lifelineChip => 32.s;
  static double get turnTagHeight => 24.s;
  static double get boardCell => 40.s;
  static double get boardCategoryIcon => 48.s;
  static double get questionSideWidth => 216.s;
  static double get questionTimerWidth => 124.s;
  static double get questionHelperTile => 60.s;

  /// «اقعد على جنب» of the other team, under the tiles.
  static double get questionBenchPill => 28.s;
  static double get questionMediaWidth => 280.s;
  static double get actingQr => 136.s;
  static double get actingMasks => 112.s;
  static double get revealCardWidth => 240.s;
  static double get revealIcon => 96.s;
  static double get revealGlow => 440.s;
  static double get revealRays => 300.s;
  static double get callFriendRing => 112.s;
  static double get callFriendStroke => 8.s;
  static double get mediaPlay => 64.s;
  static double get mediaProgress => 4.s;

  /// The longest name the profile chip shows before "…".
  static double get chipTextMaxWidth => 160.s;

  /// The 3D icon inside the balance pill, and the gap next to it.
  static double get balanceIcon => 28.s;
  static double get balanceGap => 6.s;

  // Online rooms (Figma `UI · Online`).
  static double get choiceDialogWidth => 620.s;
  static double get choiceIcon => 64.s;
  static double get roomReadyWidth => 440.s;
  static double get roomReadyIcon => 56.s;

  /// A player's seat: the 52 box (ring), the circle, the dot and the crown.
  static double get seat => 52.s;
  static double get seatCircle => 40.s;
  static double get seatDot => 12.s;
  static double get seatCrown => 18.s;

  /// The spaced digits of a room code: in the popup and in the header pill.
  static double get roomCodeSize => 32.s;
  static double get roomCodeSpacing => 6.s;
  static double get roomCodePillSpacing => 2.s;

  /// The code between the teams on the online board.
  static double get roomCodeBoxWidth => 118.s;
  static double get roomCodeBoxHeight => 62.s;
  static double get roomCodeBoxSize => 26.s;

  // Shop (Figma P1–P9) and My games (S07).
  static double get packageCardWidth => 232.s;
  static double get packageIcon => 64.s;
  static double get packageBadgeRise => 16.s;
  static double get balanceCardWidth => 280.s;
  static double get skeletonBarWidth => 96.s;
  static double get skeletonBarHeight => 12.s;

  /// A category on a «ألعابي» row (the art inside is [icon32]).
  static double get gameThumb => 44.s;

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

  /// The 2px border of inner-page cards (Figma `border/default`, 2).
  static const double cardBorder = 2;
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
