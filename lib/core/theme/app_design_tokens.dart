import 'package:flutter/material.dart';
import 'package:nanay_anita/core/constants/app_constants.dart';

/// Shared UI design tokens extracted from the Homepage (single source of truth)
/// so every page and component uses one consistent set of radii, borders,
/// shadows, spacing, and card decorations.
class AppRadii {
  AppRadii._();

  static const double card = 20.0;
  static const double cardCompact = 16.0;
  static const double input = 14.0;
  static const double bar = 26.0;
  static const double pill = 999.0;

  static final BorderRadius cardRadius = BorderRadius.circular(card);
  static final BorderRadius cardCompactRadius = BorderRadius.circular(
    cardCompact,
  );
  static final BorderRadius inputRadius = BorderRadius.circular(input);
  static final BorderRadius pillRadius = BorderRadius.circular(pill);
}

class AppBorders {
  AppBorders._();

  static const double cardWidth = 1.4;
  static const double cardHoverWidth = 1.6;
  static const double barWidth = 1.5;

  static const BorderSide cardSide = BorderSide(
    color: AppColors.cardOutline,
    width: cardWidth,
  );

  static const BorderSide subtleSide = BorderSide(
    color: AppColors.cardOutline,
    width: 1.2,
  );

  static Border get card => Border.all(
    color: AppColors.cardOutline,
    width: cardWidth,
  );

  static Border get subtle => Border.all(
    color: AppColors.cardOutline,
    width: 1.2,
  );
}

class AppShadows {
  AppShadows._();

  static final List<BoxShadow> card = [
    BoxShadow(
      color: AppColors.warmDark.withValues(alpha: 0.06),
      blurRadius: 14,
      offset: const Offset(0, 4),
    ),
  ];

  static final List<BoxShadow> cardSubtle = [
    BoxShadow(
      color: AppColors.warmDark.withValues(alpha: 0.04),
      blurRadius: 10,
      offset: const Offset(0, 3),
    ),
  ];
}

class AppSpacing {
  AppSpacing._();

  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double cardPadding = 20.0;
  static const double sectionGap = 28.0;
}

/// Reusable [BoxDecoration] factories matching the Homepage card and pill look.
class AppDecorations {
  AppDecorations._();

  static BoxDecoration card({
    Color color = AppColors.paper,
    double radius = AppRadii.card,
    Color borderColor = AppColors.cardOutline,
    double borderWidth = AppBorders.cardWidth,
    List<BoxShadow>? boxShadow,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor, width: borderWidth),
      boxShadow: boxShadow ?? AppShadows.card,
    );
  }

  static BoxDecoration compactCard({
    Color color = AppColors.paper,
    double radius = AppRadii.cardCompact,
    Color borderColor = AppColors.cardOutline,
    double borderWidth = AppBorders.cardWidth,
    List<BoxShadow>? boxShadow,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor, width: borderWidth),
      boxShadow: boxShadow ?? AppShadows.cardSubtle,
    );
  }

  static BoxDecoration pill({
    Color color = AppColors.paper,
    Color borderColor = AppColors.cardOutline,
    double borderWidth = AppBorders.cardWidth,
    List<BoxShadow>? boxShadow,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: AppRadii.pillRadius,
      border: Border.all(color: borderColor, width: borderWidth),
      boxShadow: boxShadow,
    );
  }
}
