import 'package:flutter/material.dart';
import 'package:nanay_anita/core/constants/app_constants.dart';

/// Shared UI design tokens (single source of truth) so every page, card,
/// search input, floating bar, and pill uses one cohesive set of radii,
/// hairline borders, layered shadows, spacing, and surface decorations.
class AppRadii {
  AppRadii._();

  static const double card = 20.0;
  static const double cardCompact = 16.0;
  static const double input = 16.0;
  static const double bar = 24.0;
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

  static const double hairlineWidth = 0.8;
  static const double cardWidth = 1.4;
  static const double cardHoverWidth = 1.6;
  static const double barWidth = 1.5;

  /// Crisp editorial hairline color shared across cards, search bars, and pills.
  static Color get hairlineColor => AppColors.warmBorder.withValues(alpha: 0.32);

  static BorderSide get hairlineSide => BorderSide(
    color: hairlineColor,
    width: hairlineWidth,
  );

  static Border get hairline => Border.all(
    color: hairlineColor,
    width: hairlineWidth,
  );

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

  /// Layered ambient + contact elevation for primary paper cards.
  static final List<BoxShadow> card = [
    BoxShadow(
      color: AppColors.warmDark.withValues(alpha: 0.065),
      blurRadius: 18,
      spreadRadius: -2,
      offset: const Offset(0, 6),
    ),
    BoxShadow(
      color: AppColors.warmDark.withValues(alpha: 0.03),
      blurRadius: 4,
      offset: const Offset(0, 1.5),
    ),
  ];

  /// Elevated hover state for interactive paper cards.
  static final List<BoxShadow> cardHover = [
    BoxShadow(
      color: AppColors.warmDark.withValues(alpha: 0.10),
      blurRadius: 22,
      spreadRadius: -2,
      offset: const Offset(0, 8),
    ),
    BoxShadow(
      color: AppColors.warmDark.withValues(alpha: 0.04),
      blurRadius: 6,
      offset: const Offset(0, 2),
    ),
  ];

  /// Subtle elevation for compact cards, inputs, and secondary controls.
  static final List<BoxShadow> cardSubtle = [
    BoxShadow(
      color: AppColors.warmDark.withValues(alpha: 0.045),
      blurRadius: 10,
      spreadRadius: -1,
      offset: const Offset(0, 3),
    ),
    BoxShadow(
      color: AppColors.warmDark.withValues(alpha: 0.02),
      blurRadius: 3,
      offset: const Offset(0, 1),
    ),
  ];

  /// Floating navigation chrome (top bar, bottom dock, floating canvas controls).
  static final List<BoxShadow> floating = [
    BoxShadow(
      color: AppColors.warmDark.withValues(alpha: 0.09),
      blurRadius: 22,
      spreadRadius: -2,
      offset: const Offset(0, 6),
    ),
    BoxShadow(
      color: AppColors.warmDark.withValues(alpha: 0.04),
      blurRadius: 6,
      offset: const Offset(0, 1.5),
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

/// Reusable [BoxDecoration] factories for unified surfaces across the app.
class AppDecorations {
  AppDecorations._();

  /// Standard editorial paper card with crisp hairline border and layered shadow.
  static BoxDecoration card({
    Color color = AppColors.paper,
    double radius = AppRadii.card,
    Color? borderColor,
    double borderWidth = AppBorders.hairlineWidth,
    List<BoxShadow>? boxShadow,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: borderColor ?? AppBorders.hairlineColor,
        width: borderWidth,
      ),
      boxShadow: boxShadow ?? AppShadows.card,
    );
  }

  static BoxDecoration compactCard({
    Color color = AppColors.paper,
    double radius = AppRadii.cardCompact,
    Color? borderColor,
    double borderWidth = AppBorders.hairlineWidth,
    List<BoxShadow>? boxShadow,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: borderColor ?? AppBorders.hairlineColor,
        width: borderWidth,
      ),
      boxShadow: boxShadow ?? AppShadows.cardSubtle,
    );
  }

  /// Unified search / form input container with animated focus highlight support.
  static BoxDecoration searchField({
    bool focused = false,
    double radius = AppRadii.input,
  }) {
    return BoxDecoration(
      color: AppColors.paper,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: focused
            ? AppColors.sage.withValues(alpha: 0.65)
            : AppBorders.hairlineColor,
        width: focused ? 1.2 : AppBorders.hairlineWidth,
      ),
      boxShadow: focused ? AppShadows.card : AppShadows.cardSubtle,
    );
  }

  /// Translucent warm-paper glass decoration for floating bars & viewer overlays.
  /// Falls back to higher opacity when [highContrast] is enabled.
  static BoxDecoration frostedChrome({
    double radius = AppRadii.bar,
    bool highContrast = false,
    List<BoxShadow>? boxShadow,
  }) {
    return BoxDecoration(
      color: highContrast
          ? AppColors.paper
          : AppColors.paper.withValues(alpha: 0.88),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: highContrast
            ? AppColors.cardOutline
            : AppColors.warmBorder.withValues(alpha: 0.34),
        width: highContrast ? 1.2 : AppBorders.hairlineWidth,
      ),
      boxShadow: boxShadow ?? AppShadows.floating,
    );
  }

  static BoxDecoration pill({
    Color color = AppColors.paper,
    Color? borderColor,
    double borderWidth = AppBorders.hairlineWidth,
    List<BoxShadow>? boxShadow,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: AppRadii.pillRadius,
      border: Border.all(
        color: borderColor ?? AppBorders.hairlineColor,
        width: borderWidth,
      ),
      boxShadow: boxShadow,
    );
  }
}
