import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';

/// Builds Javidan's light and dark themes on top of Material 3, using our
/// own tokens rather than a generated `ColorScheme.fromSeed` — this is a
/// deliberate, curated palette (§23), not an algorithmic one.
class AppTheme {
  AppTheme._();

  static ThemeData light({required bool isPersian}) {
    const scheme = ColorScheme.light(
      brightness: Brightness.light,
      primary: AppColors.persianBlue,
      onPrimary: AppColors.parchment,
      secondary: AppColors.burnishedGold,
      onSecondary: AppColors.ink,
      error: AppColors.deepCrimson,
      onError: AppColors.parchment,
      surface: AppColors.parchment,
      onSurface: AppColors.ink,
      surfaceContainerHighest: Color(0xFFEDE4D0),
      outline: AppColors.stone,
    );

    final textTheme = AppTypography.textTheme(isPersian: isPersian, color: AppColors.ink);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.parchment,
      textTheme: textTheme,
      dividerColor: AppColors.divider,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.parchment,
        foregroundColor: AppColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: Colors.white.withValues(alpha: 0.55),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          side: const BorderSide(color: AppColors.divider),
        ),
        margin: EdgeInsets.zero,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.parchment,
        labelStyle: textTheme.labelMedium,
        side: const BorderSide(color: AppColors.divider),
        shape: const StadiumBorder(),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.ink,
          foregroundColor: AppColors.parchment,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.radiusPill)),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.ink,
          side: const BorderSide(color: AppColors.stone),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.radiusPill)),
          textStyle: textTheme.labelLarge,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.parchment,
        indicatorColor: AppColors.burnishedGold.withValues(alpha: 0.22),
        elevation: 0,
        labelTextStyle: WidgetStateProperty.all(textTheme.labelSmall),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.parchment,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.radiusLg)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.parchment,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusLg)),
        ),
      ),
    );
  }

  static ThemeData dark({required bool isPersian}) {
    const scheme = ColorScheme.dark(
      brightness: Brightness.dark,
      primary: AppColors.nightGold,
      onPrimary: AppColors.nightInk,
      secondary: AppColors.nightGold,
      onSecondary: AppColors.nightInk,
      error: Color(0xFFCB6E6E),
      onError: AppColors.nightInk,
      surface: AppColors.nightSurface,
      onSurface: AppColors.nightParchmentText,
      surfaceContainerHighest: AppColors.nightSurfaceRaised,
      outline: AppColors.nightStone,
    );

    final textTheme = AppTypography.textTheme(isPersian: isPersian, color: AppColors.nightParchmentText);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.nightInk,
      textTheme: textTheme,
      dividerColor: AppColors.dividerDark,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.nightInk,
        foregroundColor: AppColors.nightParchmentText,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: AppColors.nightSurfaceRaised,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          side: const BorderSide(color: AppColors.dividerDark),
        ),
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.nightGold,
          foregroundColor: AppColors.nightInk,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.radiusPill)),
          textStyle: textTheme.labelLarge,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.nightInk,
        indicatorColor: AppColors.nightGold.withValues(alpha: 0.20),
        elevation: 0,
        labelTextStyle: WidgetStateProperty.all(textTheme.labelSmall),
      ),
    );
  }
}
