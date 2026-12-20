import 'package:flutter/material.dart';

/// Color tokens for Editorial Dark Mode (DESIGN.md Section 2).
class AppColors {
  AppColors._();

  static const canvas = Color(0xFF181A1B);
  static const surface = Color(0xFF222426);
  static const surfaceRaised = Color(0xFF2B2D30);
  static const surfaceSheet = Color(0xFF1E2022);
  static const stroke = Color(0xFF383B3E);
  static const scrim = Color(0x99000000); // #000000 @ 60%

  static const sage = Color(0xFF4A5D4E);
  static const sageSoft = Color(0xFF3A4A3E);
  static const terracotta = Color(0xFFE8775A);
  static const terracottaSoft = Color(0x2EE8775A); // #E8775A @ 18%
  static const sun = Color(0xFFF2C94C);

  static const textPrimary = Color(0xFFF2F2F2);
  static const textSecondary = Color(0xFFA3A3A3);
  static const textDisabled = Color(0xFF6B6E70);
  static const onCta = Color(0xFF181A1B);
  static const onSage = Color(0xFFFFFFFF);

  static const danger = Color(0xFFEB5757);
  static const dangerSoft = Color(0x24EB5757); // #EB5757 @ 14%
  static const dangerBorder = Color(0x66EB5757); // #EB5757 @ 40%
  static const success = Color(0xFF6FCF97);
  static const warning = Color(0xFFF2C94C);
}

class AppRadius {
  AppRadius._();

  static const hero = 24.0;
  static const card = 16.0;
  static const input = 14.0;
  static const badge = 12.0;
  static const sheet = 28.0;
  static const pill = 999.0;
}

class AppSpace {
  AppSpace._();

  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const xxl = 24.0;
  static const xxxl = 32.0;
}

/// Editorial serif + operational sans typography tokens (DESIGN.md Section 3).
class AppTypography {
  AppTypography._();

  static const serifFamily = 'Fraunces';
  static const serifFallback = [
    'Fraunces',
    'Georgia',
    'Times New Roman',
    'serif',
  ];

  static const sansFamily = 'Plus Jakarta Sans';
  static const sansFallback = [
    'Plus Jakarta Sans',
    'Inter',
    'Roboto',
    'sans-serif',
  ];

  static const heroHeadline = TextStyle(
    fontFamily: serifFamily,
    fontFamilyFallback: serifFallback,
    fontSize: 28,
    height: 1.2,
    fontWeight: FontWeight.w400,
    color: AppColors.onSage,
  );

  static const heroHeadlineItalic = TextStyle(
    fontFamily: serifFamily,
    fontFamilyFallback: serifFallback,
    fontSize: 28,
    height: 1.2,
    fontWeight: FontWeight.w500,
    fontStyle: FontStyle.italic,
    color: AppColors.onSage,
  );

  static const screenTitle = TextStyle(
    fontFamily: serifFamily,
    fontFamilyFallback: serifFallback,
    fontSize: 20,
    height: 1.3,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  static const sectionTitle = TextStyle(
    fontFamily: serifFamily,
    fontFamilyFallback: serifFallback,
    fontSize: 18,
    height: 1.3,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  static const greetingMuted = TextStyle(
    fontFamily: serifFamily,
    fontFamilyFallback: serifFallback,
    fontSize: 14,
    height: 1.3,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  static const greetingName = TextStyle(
    fontFamily: serifFamily,
    fontFamilyFallback: serifFallback,
    fontSize: 18,
    height: 1.3,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  static const metricLarge = TextStyle(
    fontFamily: serifFamily,
    fontFamilyFallback: serifFallback,
    fontSize: 32,
    height: 1.1,
    fontWeight: FontWeight.w400,
    fontFeatures: [FontFeature.tabularFigures()],
    color: AppColors.textPrimary,
  );

  static const itemTitle = TextStyle(
    fontFamily: sansFamily,
    fontFamilyFallback: sansFallback,
    fontSize: 16,
    height: 1.4,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  static const body = TextStyle(
    fontFamily: sansFamily,
    fontFamilyFallback: sansFallback,
    fontSize: 14,
    height: 1.5,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
  );

  static const caption = TextStyle(
    fontFamily: sansFamily,
    fontFamilyFallback: sansFallback,
    fontSize: 12,
    height: 1.4,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  static const button = TextStyle(
    fontFamily: sansFamily,
    fontFamilyFallback: sansFallback,
    fontSize: 16,
    height: 1.0,
    fontWeight: FontWeight.w600,
    color: AppColors.onCta,
  );

  static const badge = TextStyle(
    fontFamily: sansFamily,
    fontFamilyFallback: sansFallback,
    fontSize: 12,
    height: 1.2,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );

  static const numeric = TextStyle(
    fontFamily: sansFamily,
    fontFamilyFallback: sansFallback,
    fontSize: 15,
    height: 1.3,
    fontWeight: FontWeight.w600,
    fontFeatures: [FontFeature.tabularFigures()],
    color: AppColors.textPrimary,
  );
}

ThemeData buildAppTheme() {
  const colorScheme = ColorScheme.dark(
    primary: AppColors.terracotta,
    onPrimary: AppColors.onCta,
    secondary: AppColors.sage,
    onSecondary: AppColors.onSage,
    surface: AppColors.surface,
    onSurface: AppColors.textPrimary,
    error: AppColors.danger,
    onError: AppColors.onSage,
    outline: AppColors.stroke,
  );

  final baseBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppRadius.input),
    borderSide: const BorderSide(color: AppColors.stroke, width: 1),
  );

  final focusedBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppRadius.input),
    borderSide: const BorderSide(color: AppColors.textPrimary, width: 1.5),
  );

  final errorBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppRadius.input),
    borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: AppColors.canvas,
    canvasColor: AppColors.canvas,
    dividerColor: AppColors.stroke,
    focusColor: AppColors.textPrimary.withValues(alpha: 0.24),
    hoverColor: AppColors.surfaceRaised.withValues(alpha: 0.7),
    splashColor: AppColors.textPrimary.withValues(alpha: 0.08),
    textTheme: const TextTheme(
      displaySmall: AppTypography.metricLarge,
      headlineMedium: AppTypography.heroHeadline,
      titleLarge: AppTypography.screenTitle,
      titleMedium: AppTypography.sectionTitle,
      bodyLarge: AppTypography.itemTitle,
      bodyMedium: AppTypography.body,
      bodySmall: AppTypography.caption,
      labelLarge: AppTypography.button,
      labelSmall: AppTypography.badge,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpace.lg,
        vertical: AppSpace.md + 2,
      ),
      labelStyle: AppTypography.caption.copyWith(fontSize: 13),
      floatingLabelStyle: AppTypography.caption.copyWith(
        color: AppColors.textPrimary,
      ),
      hintStyle: AppTypography.body.copyWith(color: AppColors.textDisabled),
      errorStyle: AppTypography.caption.copyWith(color: AppColors.danger),
      border: baseBorder,
      enabledBorder: baseBorder,
      focusedBorder: focusedBorder,
      errorBorder: errorBorder,
      focusedErrorBorder: errorBorder,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.surfaceSheet,
      surfaceTintColor: Colors.transparent,
      modalBarrierColor: AppColors.scrim,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.surfaceRaised,
      contentTextStyle: AppTypography.body,
      behavior: SnackBarBehavior.floating,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        side: const BorderSide(color: AppColors.stroke),
      ),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: AppColors.surfaceSheet,
      surfaceTintColor: Colors.transparent,
      headerBackgroundColor: AppColors.surface,
      headerForegroundColor: AppColors.textPrimary,
      dayForegroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return AppColors.onCta;
        if (states.contains(WidgetState.disabled)) return AppColors.textDisabled;
        return AppColors.textPrimary;
      }),
      dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return AppColors.terracotta;
        return null;
      }),
      todayBorder: const BorderSide(color: AppColors.terracotta),
      todayForegroundColor: WidgetStateProperty.all(AppColors.terracotta),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.hero),
        side: const BorderSide(color: AppColors.stroke),
      ),
    ),
  );
}
