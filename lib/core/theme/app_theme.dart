import 'package:flutter/material.dart';
import 'package:nanay_anita/core/constants/app_constants.dart';
import 'package:nanay_anita/core/theme/app_design_tokens.dart';

/// Single shared Material theme for the entire memorial app.
///
/// Maps every Material [ColorScheme] role and component default directly to
/// [AppColors] so widgets that consume `Theme.of(context)` stay aligned with
/// widgets that read [AppColors] tokens directly.
class AppTheme {
  AppTheme._();

  static const ColorScheme colorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.sage,
    onPrimary: AppColors.linen,
    primaryContainer: AppColors.goldLight,
    onPrimaryContainer: AppColors.warmDark,
    secondary: AppColors.rose,
    onSecondary: AppColors.paper,
    secondaryContainer: AppColors.roseLight,
    onSecondaryContainer: AppColors.roseDeep,
    tertiary: AppColors.gold,
    onTertiary: AppColors.warmDark,
    tertiaryContainer: AppColors.goldLight,
    onTertiaryContainer: AppColors.warmDeep,
    error: AppColors.roseDeep,
    onError: AppColors.linen,
    surface: AppColors.paper,
    onSurface: AppColors.warmDark,
    surfaceContainerHighest: AppColors.parchment,
    onSurfaceVariant: AppColors.muted,
    outline: AppColors.cardOutline,
    outlineVariant: AppColors.border,
    shadow: AppColors.warmDark,
    scrim: AppColors.viewerBackground,
    inverseSurface: AppColors.charcoal,
    onInverseSurface: AppColors.linen,
    inversePrimary: AppColors.paleGold,
  );

  static final ThemeData light = ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: AppColors.cream,
    dividerColor: AppColors.border,
    // Body voice: Inter Regular in warmDark (#2E1F17) carries all non-title
    // copy across the app; Playfair Display is reserved for titles/headings.
    fontFamily: 'Inter',
    fontFamilyFallback: const [
      '-apple-system',
      'Inter',
      'Helvetica Neue',
      'Arial',
      'sans-serif',
    ],
    textTheme: const TextTheme(
      displayLarge: TextStyle(
        fontFamily: 'PlayfairDisplay',
        fontFamilyFallback: ['Times New Roman', 'serif'],
        fontWeight: FontWeight.w600,
        height: 1.05,
        letterSpacing: -0.6,
        color: AppColors.warmDeep,
      ),
      displayMedium: TextStyle(
        fontFamily: 'PlayfairDisplay',
        fontFamilyFallback: ['Times New Roman', 'serif'],
        fontWeight: FontWeight.w600,
        height: 1.08,
        letterSpacing: -0.5,
        color: AppColors.warmDeep,
      ),
      displaySmall: TextStyle(
        fontFamily: 'PlayfairDisplay',
        fontFamilyFallback: ['Times New Roman', 'serif'],
        fontWeight: FontWeight.w600,
        height: 1.1,
        letterSpacing: -0.4,
        color: AppColors.warmDeep,
      ),
      headlineLarge: TextStyle(
        fontFamily: 'PlayfairDisplay',
        fontFamilyFallback: ['Times New Roman', 'serif'],
        fontWeight: FontWeight.w600,
        height: 1.12,
        letterSpacing: -0.4,
        color: AppColors.warmDeep,
      ),
      headlineMedium: TextStyle(
        fontFamily: 'PlayfairDisplay',
        fontFamilyFallback: ['Times New Roman', 'serif'],
        fontWeight: FontWeight.w600,
        height: 1.15,
        letterSpacing: -0.3,
        color: AppColors.warmDeep,
      ),
      headlineSmall: TextStyle(
        fontFamily: 'PlayfairDisplay',
        fontFamilyFallback: ['Times New Roman', 'serif'],
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: -0.2,
        color: AppColors.warmDeep,
      ),
      titleLarge: TextStyle(
        fontFamily: 'Inter',
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 1.25,
        letterSpacing: -0.25,
        color: AppColors.warmDeep,
      ),
      titleMedium: TextStyle(
        fontFamily: 'Inter',
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.3,
        letterSpacing: -0.15,
        color: AppColors.warmDeep,
      ),
      titleSmall: TextStyle(
        fontFamily: 'Inter',
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.35,
        letterSpacing: -0.05,
        color: AppColors.warmDeep,
      ),
      bodyLarge: TextStyle(
        fontFamily: 'Inter',
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.55,
        color: AppColors.warmDark,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'Inter',
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: AppColors.warmDark,
      ),
      bodySmall: TextStyle(
        fontFamily: 'Inter',
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.45,
        letterSpacing: 0.1,
        color: AppColors.warmMid,
      ),
      labelLarge: TextStyle(
        fontFamily: 'Inter',
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.05,
        color: AppColors.warmDark,
      ),
      labelMedium: TextStyle(
        fontFamily: 'Inter',
        fontSize: 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.15,
        color: AppColors.warmMid,
      ),
      labelSmall: TextStyle(
        fontFamily: 'Inter',
        fontSize: 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.3,
        color: AppColors.warmMid,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.fieldPaper,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      hintStyle: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 14,
        color: AppColors.muted,
      ),
      prefixIconColor: AppColors.iconBrown,
      suffixIconColor: AppColors.muted,
      border: OutlineInputBorder(
        borderRadius: AppRadii.inputRadius,
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: AppRadii.inputRadius,
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: AppRadii.inputRadius,
        borderSide: const BorderSide(color: AppColors.sage, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: AppRadii.inputRadius,
        borderSide: const BorderSide(color: AppColors.terracotta),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: AppRadii.inputRadius,
        borderSide: const BorderSide(color: AppColors.terracotta, width: 1.5),
      ),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: AppColors.sage,
      selectionColor: AppColors.sage.withValues(alpha: 0.22),
      selectionHandleColor: AppColors.sage,
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: AppColors.iconBrown,
        minimumSize: const Size(44, 44),
        shape: const CircleBorder(),
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.sage,
      linearTrackColor: AppColors.border,
      circularTrackColor: AppColors.border,
    ),
    hoverColor: AppColors.sage.withValues(alpha: 0.08),
    focusColor: AppColors.sage.withValues(alpha: 0.14),
    splashColor: AppColors.sage.withValues(alpha: 0.12),
    highlightColor: AppColors.sage.withValues(alpha: 0.06),
    dividerTheme: const DividerThemeData(color: AppColors.border, thickness: 1),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.paper,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.cardRadius,
        side: AppBorders.cardSide,
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.paper,
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      color: AppColors.paper,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.cardRadius,
        side: AppBorders.cardSide,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.charcoal,
      contentTextStyle: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 13,
        color: AppColors.paper,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.sage,
        foregroundColor: AppColors.linen,
        minimumSize: const Size(0, 48),
        shape: const StadiumBorder(),
        elevation: 0,
        shadowColor: Colors.transparent,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.sage,
        foregroundColor: AppColors.linen,
        minimumSize: const Size(0, 48),
        shape: const StadiumBorder(),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.warmMid,
        minimumSize: const Size(0, 44),
        shape: const StadiumBorder(),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textDark,
        side: AppBorders.cardSide,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.pillRadius),
        minimumSize: const Size(0, 44),
      ),
    ),
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.dragged)) {
          return AppColors.warmMid.withValues(alpha: 0.55);
        }
        return AppColors.muted.withValues(alpha: 0.30);
      }),
      radius: const Radius.circular(6),
      thickness: const WidgetStatePropertyAll<double>(6.0),
    ),
    tooltipTheme: TooltipThemeData(
      waitDuration: const Duration(milliseconds: 350),
      showDuration: const Duration(milliseconds: 1800),
      decoration: BoxDecoration(
        color: AppColors.charcoal.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColors.gold.withValues(alpha: 0.3),
          width: 0.6,
        ),
      ),
      textStyle: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 12,
        color: AppColors.linen,
      ),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: _NoPageTransitionsBuilder(),
        TargetPlatform.iOS: _NoPageTransitionsBuilder(),
        TargetPlatform.linux: _NoPageTransitionsBuilder(),
        TargetPlatform.macOS: _NoPageTransitionsBuilder(),
        TargetPlatform.windows: _NoPageTransitionsBuilder(),
        TargetPlatform.fuchsia: _NoPageTransitionsBuilder(),
      },
    ),
  );
}

class _NoPageTransitionsBuilder extends PageTransitionsBuilder {
  const _NoPageTransitionsBuilder();

  @override
  Duration get transitionDuration => Duration.zero;

  @override
  Duration get reverseTransitionDuration => Duration.zero;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => child;
}
