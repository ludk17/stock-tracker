import 'package:flutter/material.dart';

/// Palette for the app. Dark mode only: there is no light variant.
abstract final class AppColors {
  static const background = Color(0xFF0A0C0F);
  static const surface = Color(0xFF14171C);
  static const surfaceHigh = Color(0xFF1C2027);
  static const border = Color(0xFF242932);
  static const divider = Color(0xFF16191E);

  static const textPrimary = Color(0xFFF2F4F7);
  static const textSecondary = Color(0xFF9AA3AF);
  static const textTertiary = Color(0xFF636B78);

  static const accent = Color(0xFF8AA4FF);
  static const positive = Color(0xFF3DD68C);
  static const negative = Color(0xFFFF6B6B);

  /// The star of a favorite.
  static const favorite = Color(0xFFF5A524);
  static const neutral = textSecondary;

  // Market tints, used by avatars.
  static const marketUs = Color(0xFF5B8DEF);
  static const marketBvl = Color(0xFFE5484D);
  static const marketCrypto = Color(0xFFF5A524);
}

abstract final class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;

  static const screenPadding = EdgeInsets.symmetric(horizontal: lg);
  static const radius = 16.0;
  static const radiusSm = 10.0;
}

abstract final class AppTextStyles {
  static const _tabular = [FontFeature.tabularFigures()];

  static const display = TextStyle(
    fontSize: 38,
    fontWeight: FontWeight.w700,
    letterSpacing: -1.2,
    color: AppColors.textPrimary,
    fontFeatures: _tabular,
  );
  static const title = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.4,
    color: AppColors.textPrimary,
  );
  static const bodyStrong = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    fontFeatures: _tabular,
  );
  static const body = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    fontFeatures: _tabular,
  );
  static const caption = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    fontFeatures: _tabular,
  );
  static const label = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: AppColors.textSecondary,
    letterSpacing: 0.2,
  );
}

ThemeData buildAppTheme() {
  final base = ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.accent,
      surface: AppColors.background,
      onSurface: AppColors.textPrimary,
      error: AppColors.negative,
    ),
  );
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.background,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    dividerColor: AppColors.border,
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surface,
      indicatorColor: AppColors.surfaceHigh,
      surfaceTintColor: Colors.transparent,
      height: 64,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: states.contains(WidgetState.selected)
              ? AppColors.textPrimary
              : AppColors.textTertiary,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? AppColors.textPrimary
              : AppColors.textTertiary,
        ),
      ),
    ),
    // Placeholders in grey, so they never read as typed text.
    inputDecorationTheme: const InputDecorationTheme(
      hintStyle: TextStyle(color: AppColors.textTertiary),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.accent,
    ),
  );
}
