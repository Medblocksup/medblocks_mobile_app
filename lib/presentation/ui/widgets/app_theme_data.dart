import 'package:flutter/material.dart';
import 'package:medical_app/presentation/ui/utility/app_colors.dart';

class AppThemeData {
  static final lightTheme = ThemeData(
    fontFamily: 'mn',
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primaryColor,
      primary: AppColors.primaryDarkColor,
      onPrimary: AppColors.whiteColor,
      primaryContainer: AppColors.softColor,
      onPrimaryContainer: AppColors.primaryDarkColor,
      secondary: AppColors.primaryColor,
      onSecondary: AppColors.whiteColor,
      secondaryContainer: AppColors.softColor,
      onSecondaryContainer: AppColors.textColor,
      tertiary: AppColors.successDarkColor,
      onTertiary: AppColors.whiteColor,
      tertiaryContainer: AppColors.successSurfaceColor,
      onTertiaryContainer: AppColors.successDarkColor,
      error: AppColors.primaryDarkColor,
      surface: AppColors.whiteColor,
      onSurface: AppColors.textColor,
      onSurfaceVariant: AppColors.mutedColor,
      surfaceContainerLowest: AppColors.whiteColor,
      surfaceContainerLow: AppColors.bgColor,
      surfaceContainer: AppColors.bgColor,
      surfaceContainerHigh: AppColors.bgColor,
      surfaceContainerHighest: AppColors.outlineColor,
      surfaceTint: Colors.transparent,
      outline: AppColors.navMutedColor,
      outlineVariant: AppColors.outlineColor,
      shadow: AppColors.shadowColor,
    ),
    scaffoldBackgroundColor: AppColors.bgColor,
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.primaryColor,
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: AppColors.whiteColor,
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      border: OutlineInputBorder(
        borderSide: BorderSide(color: AppColors.outlineColor),
      ),
      hintStyle: TextStyle(color: AppColors.mutedColor, fontFamily: 'mn'),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: AppColors.primaryDarkColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: AppColors.outlineColor),
      ),
      errorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: AppColors.primaryDarkColor),
      ),
    ),
    textTheme: const TextTheme(
      titleLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        fontFamily: 'Poppins',
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: AppColors.mutedColor,
        fontFamily: 'Poppins',
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryDarkColor,
        foregroundColor: AppColors.whiteColor,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: const TextStyle(fontSize: 14, letterSpacing: 0.5),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primaryDarkColor,
        foregroundColor: AppColors.whiteColor,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: AppColors.primaryDarkColor),
    ),
    appBarTheme: const AppBarTheme(
      titleTextStyle: TextStyle(fontSize: 18, color: AppColors.textColor),
      backgroundColor: AppColors.whiteColor,
      foregroundColor: AppColors.textColor,
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: const CardThemeData(
      color: AppColors.whiteColor,
      surfaceTintColor: Colors.transparent,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.whiteColor,
      modalBackgroundColor: AppColors.whiteColor,
      surfaceTintColor: Colors.transparent,
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.whiteColor,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: AppColors.primaryColor,
      unselectedItemColor: AppColors.navMutedColor,
      elevation: 0,
    ),
  );
}

AppBar medicineAppBar(
  String title, {
  Widget? leading,
  List<Widget>? actions,
}) =>
    AppBar(
      leading: leading,
      actions: actions,
      title: Text(title),
      titleTextStyle: const TextStyle(
        color: AppColors.whiteColor,
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
      backgroundColor: AppColors.primaryColor,
      foregroundColor: AppColors.whiteColor,
    );
