import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:nita/core/constants/app_constants.dart';
import 'package:nita/core/utils/motion.dart';

/// Shared responsive breakpoints, spacing helpers, and adaptive modal helper
/// so the memorial scales cleanly across phones, tablets, and desktop web
/// while preserving the exact mobile layout and design system.
class Responsive {
  static const double mobileBreakpoint = 600;
  static const double desktopBreakpoint = 1024;
  static const double wideDesktopBreakpoint = 1360;

  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < mobileBreakpoint;

  static bool isTablet(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return w >= mobileBreakpoint && w < desktopBreakpoint;
  }

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= desktopBreakpoint;

  static bool isWideDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= wideDesktopBreakpoint;

  static double contentMaxWidth(BuildContext context) {
    if (isWideDesktop(context)) return 1200;
    if (isDesktop(context)) return 1120;
    if (isTablet(context)) return 750;
    return double.infinity;
  }

  static EdgeInsets pagePadding(BuildContext context) {
    if (isMobile(context)) return const EdgeInsets.all(16);
    if (isTablet(context)) return const EdgeInsets.all(24);
    return const EdgeInsets.all(32);
  }

  static double horizontalPadding(BuildContext context) {
    if (isDesktop(context)) return 32;
    if (isTablet(context)) return 24;
    return 16;
  }

  /// Bottom scroll clearance: desktop moves navigation into the top bar so
  /// tabs do not need to reserve space for the floating bottom nav.
  static double bottomNavClearance(BuildContext context) =>
      isDesktop(context) ? 48 : 88;

  static double heroHeaderPaddingTop(BuildContext context) {
    if (isMobile(context)) return 48;
    return 60;
  }

  /// Opens a centered dialog on desktop viewports (`>= 1024px`) and preserves
  /// the existing modal bottom sheet on mobile and tablet viewports.
  static Future<T?> showAdaptiveModal<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    double desktopMaxWidth = 520,
    Color backgroundColor = AppColors.paper,
    bool isScrollControlled = true,
    bool useSafeArea = true,
    double mobileTopRadius = 20,
    bool transparentSheet = false,
  }) {
    if (isDesktop(context)) {
      return showGeneralDialog<T>(
        context: context,
        barrierDismissible: true,
        barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
        barrierColor: AppColors.viewerBackground.withValues(alpha: 0.54),
        transitionDuration: AppMotion.modalEnter,
        transitionBuilder: AppMotion.modalTransitionBuilder,
        pageBuilder: (dialogContext, _, _) {
          final maxHeight = MediaQuery.sizeOf(dialogContext).height * 0.86;
          return Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 32,
              vertical: 28,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: desktopMaxWidth,
                maxHeight: maxHeight,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.gold.withValues(alpha: 0.28),
                    width: 0.8,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.warmDark.withValues(alpha: 0.22),
                      blurRadius: 32,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Material(
                  color: Colors.transparent,
                  child: builder(dialogContext),
                ),
              ),
            ),
          );
        },
      );
    }

    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      useSafeArea: useSafeArea,
      sheetAnimationStyle: AppMotion.sheetAnimationStyle(context),
      backgroundColor: transparentSheet ? Colors.transparent : backgroundColor,
      shape: transparentSheet
          ? null
          : RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(mobileTopRadius),
              ),
            ),
      builder: builder,
    );
  }
}

/// Enables mouse and trackpad drag gestures alongside touch so horizontal
/// lists, filter strips, and page views respond smoothly on desktop web.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
    PointerDeviceKind.unknown,
  };
}

/// Lightweight hover wrapper for clickable cards and controls on desktop web:
/// provides a click cursor and passes live hover state to [builder].
class HoverBuilder extends StatefulWidget {
  final Widget Function(BuildContext context, bool hovered) builder;
  final MouseCursor cursor;
  final bool enabled;

  const HoverBuilder({
    super.key,
    required this.builder,
    this.cursor = SystemMouseCursors.click,
    this.enabled = true,
  });

  @override
  State<HoverBuilder> createState() => _HoverBuilderState();
}

class _HoverBuilderState extends State<HoverBuilder> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) {
      return widget.builder(context, false);
    }
    return MouseRegion(
      cursor: widget.cursor,
      onEnter: (_) {
        if (!_hovered) setState(() => _hovered = true);
      },
      onExit: (_) {
        if (_hovered) setState(() => _hovered = false);
      },
      child: widget.builder(context, _hovered),
    );
  }
}
