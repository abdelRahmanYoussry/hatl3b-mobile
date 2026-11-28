import 'package:flutter/material.dart';
import 'package:size_config/size_config.dart';

import '../utils/text_style_builder.dart';
import '../widgets/dialogs/app_alert_dialog/app_alert_dialog_theme.dart';
import 'extensions/spacing_theme.dart';
import 'tokens/app_colors.dart';
import 'tokens/app_dimens.dart';
import 'tokens/app_fonts.dart';

/// Builds the app ThemeData from tokens. Widgets read styles from the theme
/// (`Theme.of`, `XTheme.of(context)`) and never hard-code colors or sizes.
///
/// Must be called below SizeConfigInit (it uses .h / .sp).
ThemeData buildAppTheme({Locale locale = const Locale('ar')}) {
  final headingFont = AppFonts.headingFor(locale);
  final bodyFont = AppFonts.bodyFor(locale);
  const colorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.primary,
    onPrimary: AppColors.onPrimary,
    primaryContainer: AppColors.highlight,
    onPrimaryContainer: AppColors.onHighlight,
    secondary: AppColors.action,
    onSecondary: AppColors.onAction,
    tertiary: AppColors.accent,
    onTertiary: AppColors.onAccent,
    error: AppColors.error,
    onError: AppColors.onState,
    surface: AppColors.surface,
    onSurface: AppColors.textPrimary,
    surfaceContainerHighest: AppColors.surfaceVariant,
    outline: AppColors.border,
  );

  final radius = BorderRadius.circular(AppDimens.radiusM);
  final inputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppDimens.radiusS),
    borderSide: const BorderSide(color: AppColors.border),
  );

  final textTheme = TextTheme(
    displayMedium: TextStyleBuilder(
      fontWeight: FontWeight.w700,
      fontSize: 40.sp,
      color: AppColors.textPrimary,
      fontFamily: headingFont,
    ),
    headlineMedium: TextStyleBuilder(
      fontWeight: FontWeight.w700,
      fontSize: 24.sp,
      color: AppColors.textPrimary,
      fontFamily: headingFont,
    ),
    titleLarge: TextStyleBuilder(
      fontWeight: FontWeight.w700,
      fontSize: 20.sp,
      color: AppColors.textPrimary,
      fontFamily: headingFont,
    ),
    titleMedium: TextStyleBuilder(
      fontWeight: FontWeight.w700,
      fontSize: 16.sp,
      color: AppColors.textPrimary,
      fontFamily: headingFont,
    ),
    bodyLarge: TextStyleBuilder(
      fontWeight: FontWeight.w500,
      fontSize: 16.sp,
      color: AppColors.textPrimary,
      fontFamily: bodyFont,
    ),
    bodyMedium: TextStyleBuilder(
      fontWeight: FontWeight.w400,
      fontSize: 14.sp,
      color: AppColors.textPrimary,
      fontFamily: bodyFont,
    ),
    labelLarge: TextStyleBuilder(
      fontWeight: FontWeight.w700,
      fontSize: 16.sp,
      color: AppColors.onPrimary,
      fontFamily: bodyFont,
    ),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: AppColors.background,
    fontFamily: bodyFont,
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      centerTitle: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      toolbarHeight: AppDimens.appBarHeight,
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.textPrimary,
      titleTextStyle: textTheme.titleLarge,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        disabledBackgroundColor: AppColors.primary.withValues(alpha: .5),
        minimumSize: Size(double.infinity, AppDimens.buttonHeight),
        shape: RoundedRectangleBorder(borderRadius: radius),
        textStyle: textTheme.labelLarge,
        elevation: 0,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: const BorderSide(color: AppColors.primary),
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      border: inputBorder,
      enabledBorder: inputBorder,
      focusedBorder: inputBorder.copyWith(borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
      errorBorder: inputBorder.copyWith(borderSide: const BorderSide(color: AppColors.error)),
      hintStyle: TextStyleBuilder(fontWeight: FontWeight.w400, fontSize: 14.sp, color: AppColors.textSecondary),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.textPrimary,
      shape: RoundedRectangleBorder(borderRadius: radius),
    ),
    extensions: [
      SpacingTheme(
        pagePadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        sheetPadding: EdgeInsets.symmetric(horizontal: 20.w),
        dialogPadding: EdgeInsets.symmetric(horizontal: 20.w),
      ),
      AppAlertDialogTheme(
        titleStyle: textTheme.titleLarge!,
        messageStyle: TextStyleBuilder(fontWeight: FontWeight.w400, fontSize: 14.sp, color: AppColors.textSecondary),
      ),
    ],
  );
}
