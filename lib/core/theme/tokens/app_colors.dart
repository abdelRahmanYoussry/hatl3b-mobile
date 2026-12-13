import 'package:flutter/painting.dart';

/// Design tokens: the ONLY place raw color values live.
///
/// Mirrors the Figma variables of `02 Design System` (Foundations / Colors):
/// the primitive scales first, then the semantic names widgets use.
///
/// Brand contrast rules:
/// - Never use yellow (`accent`) text on a light background.
/// - White text on `action` orange must be bold and large.
abstract final class AppColors {
  // ---------------------------------------------------------------------------
  // Primitives (Figma `color/*`). Prefer the semantic names below in widgets.
  // ---------------------------------------------------------------------------
  static const purple50 = Color(0xFFF6EEFE);
  static const purple100 = Color(0xFFEBD9FD);
  static const purple200 = Color(0xFFD7B3FB);
  static const purple300 = Color(0xFFC47BFA);
  static const purple400 = Color(0xFFAD3EF9);
  static const purple500 = Color(0xFF8A1FD6);
  static const purple600 = Color(0xFF6A0FAE);
  static const purple700 = Color(0xFF540690);
  static const purple800 = Color(0xFF430272);
  static const purple900 = Color(0xFF28034B);

  static const yellow50 = Color(0xFFFFFBE6);
  static const yellow100 = Color(0xFFFFF4B3);
  static const yellow300 = Color(0xFFFDE45A);
  static const yellow500 = Color(0xFFFCD405);
  static const yellow700 = Color(0xFFD9A900);
  static const yellow900 = Color(0xFF7A5C00);

  static const orange50 = Color(0xFFFFF1EA);
  static const orange100 = Color(0xFFFEDCC9);
  static const orange300 = Color(0xFFFB8F57);
  static const orange500 = Color(0xFFF85810);
  static const orange700 = Color(0xFFC43F05);
  static const orange900 = Color(0xFF6E2302);

  static const neutral0 = Color(0xFFFFFFFF);
  static const neutral50 = Color(0xFFFBF8F9);
  static const neutral100 = Color(0xFFF3EEF5);
  static const neutral200 = Color(0xFFE6DEEB);
  static const neutral300 = Color(0xFFCFC3D8);
  static const neutral500 = Color(0xFF8C7F99);
  static const neutral700 = Color(0xFF4F4560);
  static const neutral900 = Color(0xFF1E1428);

  static const green100 = Color(0xFFDDF5E6);
  static const green300 = Color(0xFF5BD08A);
  static const green500 = Color(0xFF22A65A);
  static const green700 = Color(0xFF187A42);

  static const red100 = Color(0xFFFDE2E3);
  static const red500 = Color(0xFFE5303B);
  static const red700 = Color(0xFFB0202A);

  // ---------------------------------------------------------------------------
  // Brand
  // ---------------------------------------------------------------------------
  /// Hatl3ab Purple (`bg/brand`).
  static const primary = purple800;
  static const onPrimary = neutral0;

  /// Play Yellow. Never use as text on a light background.
  static const accent = yellow500;
  static const onAccent = dark;

  /// Action Orange. White text on this surface must be bold and large.
  static const action = orange500;
  static const onAction = neutral0;

  /// Midnight Purple (`bg/brand-deep`, `text/primary`).
  static const dark = purple900;
  static const onDark = neutral0;

  /// Electric Violet (`border/focus`, Team 1).
  static const highlight = purple400;
  static const onHighlight = neutral0;

  // ---------------------------------------------------------------------------
  // Surfaces (`bg/*`, `border/*`)
  // ---------------------------------------------------------------------------
  /// Soft White (`bg/canvas`).
  static const background = neutral50;
  static const surface = neutral0;

  /// `bg/surface-sunken`.
  static const surfaceVariant = neutral100;

  /// `bg/brand-soft`.
  static const brandSoft = purple50;

  /// `border/default`.
  static const border = neutral200;

  /// `border/brand-soft`.
  static const borderBrandSoft = purple100;

  /// `border/focus`: inputs and chips get a 2px ring of this color.
  static const focus = purple400;

  /// `bg/overlay`: dialog scrim (used with opacity).
  static const overlay = purple900;

  /// Behind the status and navigation bars (white icons), the banner's edge.
  static const systemBars = purple800;

  /// The home banner's purple glow (Figma `Home Banner`, center → edges).
  static const List<Color> homeBannerGradient = [purple400, Color(0xFF8C27D4), purple600, Color(0xFF570990), purple800];
  static const List<double> homeBannerGradientStops = [0, .225, .45, .725, 1];

  /// The soft shadow under the home showcase cards (#28034B at 25%).
  static const showcaseCardShadow = Color(0x4028034B);

  /// Showcase card art: (top, bottom, 3D edge), used in turn.
  static const List<(Color, Color, Color)> showcasePalettes = [
    (purple300, purple500, purple700),
    (yellow300, yellow500, yellow700),
    (orange300, orange500, orange700),
    (green300, green500, green700),
  ];

  /// The purple radial background of the splash (center → edges).
  static const List<Color> splashGradient = [Color(0xFF6B0FAD), Color(0xFF4A097C), Color(0xFF390664), purple900];
  static const List<double> splashGradientStops = [0, .5, .75, 1];

  /// Splash progress track: white at 18%.
  static const progressTrack = Color(0x2EFFFFFF);

  /// Splash loading text: white at 85%.
  static const textOnBrandSoft = Color(0xD9FFFFFF);

  /// White at 16% on purple surfaces (icon buttons "On Brand").
  static const onBrandTint = Color(0x29FFFFFF);

  // ---------------------------------------------------------------------------
  // Text & icons (`text/*`, `icon/*`)
  // ---------------------------------------------------------------------------
  static const textPrimary = purple900;
  static const textSecondary = neutral700;
  static const textMuted = neutral500;
  static const textDisabled = neutral500;
  static const textBrand = purple800;
  static const textOnBrand = neutral0;
  static const textOnYellow = purple900;

  static const iconPrimary = purple800;
  static const iconMuted = neutral500;
  static const iconOnBrand = neutral0;

  // ---------------------------------------------------------------------------
  // Actions: a face color and the darker 4px "3D" edge under it (`action/*`).
  // ---------------------------------------------------------------------------
  static const actionPrimary = yellow500;
  static const actionPrimaryEdge = yellow700;
  static const actionSecondary = purple500;
  static const actionSecondaryEdge = purple700;
  static const actionAlert = orange500;
  static const actionAlertEdge = orange700;
  static const actionDisabled = neutral200;
  static const actionDisabledEdge = neutral300;

  /// `card/edge`: the 3D edge under white cards.
  static const cardEdge = purple100;

  /// `chip/*`.
  static const chipSelected = purple500;
  static const chipDefault = purple50;

  // ---------------------------------------------------------------------------
  // Teams (`team/*`): Team 1 = Electric Violet, Team 2 = Action Orange.
  // ---------------------------------------------------------------------------
  static const teamA = purple400;
  static const onTeamA = neutral0;
  static const teamASoft = purple50;
  static const teamB = orange500;
  static const onTeamB = neutral0;
  static const teamBSoft = orange50;

  // ---------------------------------------------------------------------------
  // Status (`status/*`)
  // ---------------------------------------------------------------------------
  static const success = green500;
  static const successSoft = green100;
  static const error = red500;
  static const errorSoft = red100;

  /// The confetti on the winner / draw screen (brand colors).
  static const confetti = [yellow500, orange500, purple400, purple200, neutral0];

  /// The question timer after `questionWarnSeconds` (no Figma token yet).
  static const warning = orange500;
  static const onState = neutral0;

  // ---------------------------------------------------------------------------
  // Shadows (`Soft/*`): purple900 with alpha.
  // ---------------------------------------------------------------------------
  /// `Soft/Card`: #28034B at 8%.
  static const softCardShadow = Color(0x1428034B);

  /// `Soft/Dialog`: #28034B at 16%.
  /// The board category image boxes, in turn (Figma S03).
  static const boardCategoryTints = [yellow100, orange100, purple100, green100];

  /// The result screen (Figma S06) and the full-screen media (P09).
  static const resultBackground = Color(0xFF1A0038);
  static const resultShade = Color(0xF2140033);
  static const resultGlow = Color(0x99FFCC26);

  /// The celebration loop (Figma S06 motion): confetti rain and firework sparks.
  static const celebrationBlue = Color(0xFF6BD9FF);
  static const celebrationRocket = Color(0xFFFFF2B3);
  static const celebrationTrail = Color(0xE6FFE580);
  static const celebrationPieces = [yellow500, orange500, purple400, neutral0, celebrationBlue];
  static const mediaBackground = Color(0xFF0E0020);
  static const mediaTrack = Color(0x33FFFFFF);

  static const softDialogShadow = Color(0x2928034B);
}
