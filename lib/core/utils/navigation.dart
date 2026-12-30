import 'package:flutter/material.dart';
import 'package:nita/core/utils/motion.dart';

/// Consistent page route used for pushed views and full-screen overlays.
///
/// Uses Emil Kowalski's crisp ease-out curve with asymmetric enter/exit timing
/// (240ms enter, 180ms exit) and a subtle fade + gentle rise (or pure fade for
/// non-opaque overlays / reduced-motion users).
Route<T> fadeRoute<T>(
  Widget page, {
  Duration duration = AppMotion.pageEnter,
  Duration reverseDuration = AppMotion.pageExit,
  bool opaque = true,
  Color? barrierColor,
  bool barrierDismissible = false,
  bool animate = true,
}) {
  return PageRouteBuilder<T>(
    opaque: opaque,
    barrierColor: barrierColor,
    barrierDismissible: barrierDismissible,
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (!animate) return child;
      if (!opaque) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: AppMotion.easeOut,
          reverseCurve: AppMotion.easeOut,
        );
        return FadeTransition(opacity: curved, child: child);
      }
      return AppMotion.pageTransitionBuilder(
        context,
        animation,
        secondaryAnimation,
        child,
      );
    },
    transitionDuration: animate ? duration : Duration.zero,
    reverseTransitionDuration: animate ? reverseDuration : Duration.zero,
  );
}

/// Seamless cross-dissolve route for shared-ground handoffs (Splash → Home,
/// Splash → Entry, Entry → Home).
///
/// Unlike [fadeRoute] — which slides and scales pushed sub-pages like a card —
/// this keeps the full parchment canvas completely still and dissolves the new
/// route in with a pure GPU-composited fade. That prevents viewport-edge seams
/// and stops the route transition from colliding with the homepage's own
/// coordinated entrance choreography.
Route<T> splashHandoffRoute<T>(
  Widget page, {
  Duration duration = AppMotion.splashHandoff,
  bool animate = true,
}) {
  return PageRouteBuilder<T>(
    opaque: true,
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (!animate) return child;
      final curved = CurvedAnimation(
        parent: animation,
        curve: AppMotion.easeOut,
        reverseCurve: AppMotion.easeOut,
      );
      return FadeTransition(opacity: curved, child: child);
    },
    transitionDuration: animate ? duration : Duration.zero,
    reverseTransitionDuration: animate ? AppMotion.pageExit : Duration.zero,
  );
}

/// Overlay route for full-screen media viewers (photo lightbox, memory photo
/// preview, member portrait viewer): subtle scale-from-0.96 + fade with
/// asymmetric timing.
Route<T> overlayRoute<T>(
  Widget page, {
  Color? barrierColor,
  bool barrierDismissible = true,
}) {
  return PageRouteBuilder<T>(
    opaque: false,
    barrierColor: barrierColor,
    barrierDismissible: barrierDismissible,
    transitionDuration: AppMotion.overlayEnter,
    reverseTransitionDuration: AppMotion.overlayExit,
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: AppMotion.overlayTransitionBuilder,
  );
}
