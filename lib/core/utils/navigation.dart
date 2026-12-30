import 'package:flutter/material.dart';

/// Instant page route used for pushed views and overlays (no route transition
/// animation — destination pages run their own in-animation instead).
Route<T> fadeRoute<T>(
  Widget page, {
  Duration duration = Duration.zero,
  Duration reverseDuration = Duration.zero,
  bool opaque = true,
  Color? barrierColor,
  bool barrierDismissible = false,
  bool animate = false,
}) {
  return PageRouteBuilder<T>(
    opaque: opaque,
    barrierColor: barrierColor,
    barrierDismissible: barrierDismissible,
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (_, _, _, child) => child,
    transitionDuration: Duration.zero,
    reverseTransitionDuration: Duration.zero,
  );
}

/// Instant route handoff leaving the splash / entry screen (no route transition
/// animation so the incoming page's choreographed in-animation plays cleanly).
Route<T> splashHandoffRoute<T>(
  Widget page, {
  Duration duration = Duration.zero,
  bool animate = false,
}) {
  return PageRouteBuilder<T>(
    opaque: true,
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (_, _, _, child) => child,
    transitionDuration: Duration.zero,
    reverseTransitionDuration: Duration.zero,
  );
}

/// Instant overlay route for full-screen media viewers (no route transition
/// animation).
Route<T> overlayRoute<T>(
  Widget page, {
  Color? barrierColor,
  bool barrierDismissible = true,
}) {
  return PageRouteBuilder<T>(
    opaque: false,
    barrierColor: barrierColor,
    barrierDismissible: barrierDismissible,
    transitionDuration: Duration.zero,
    reverseTransitionDuration: Duration.zero,
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (_, _, _, child) => child,
  );
}
