import 'package:flutter/material.dart';
import 'package:nanay_anita/core/constants/app_constants.dart';
import 'package:nanay_anita/core/theme/app_design_tokens.dart';
import 'package:nanay_anita/core/utils/motion.dart';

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

  static ThemeData get light => ThemeData(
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
      bodyLarge: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
        color: AppColors.warmDark,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
        color: AppColors.warmDark,
      ),
      bodySmall: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
        color: AppColors.warmDark,
      ),
      labelLarge: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
        color: AppColors.warmDark,
      ),
      labelMedium: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
        color: AppColors.warmDark,
      ),
      labelSmall: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
        color: AppColors.warmDark,
      ),
    ),
    hoverColor: AppColors.gold.withValues(alpha: 0.08),
    focusColor: AppColors.gold.withValues(alpha: 0.14),
    splashColor: AppColors.rose.withValues(alpha: 0.12),
    highlightColor: AppColors.rose.withValues(alpha: 0.06),
    dividerTheme: const DividerThemeData(
      color: AppColors.border,
      thickness: 1,
    ),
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
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.sage,
        foregroundColor: AppColors.linen,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: AppColors.warmMid),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textDark,
        side: AppBorders.cardSide,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.pillRadius),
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
        TargetPlatform.android: _EmilPageTransitionsBuilder(),
        TargetPlatform.iOS: _EmilPageTransitionsBuilder(),
        TargetPlatform.linux: _EmilPageTransitionsBuilder(),
        TargetPlatform.macOS: _EmilPageTransitionsBuilder(),
        TargetPlatform.windows: _EmilPageTransitionsBuilder(),
        TargetPlatform.fuchsia: _EmilPageTransitionsBuilder(),
      },
    ),
  );
}

class _EmilPageTransitionsBuilder extends PageTransitionsBuilder {
  const _EmilPageTransitionsBuilder();

  @override
  Duration get transitionDuration => AppMotion.pageEnter;

  @override
  Duration get reverseTransitionDuration => AppMotion.pageExit;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return AppMotion.pageTransitionBuilder(
      context,
      animation,
      secondaryAnimation,
      child,
    );
  }
}
