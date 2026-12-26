import 'package:flutter/material.dart';

/// Page route used for full-screen overlays and pushed views.
///
/// Instant by default (no transition animation). Pass [animate] = true only
/// for routes that explicitly preserve a fade transition (such as the
/// Huling Araw candle gate).
Route<T> fadeRoute<T>(
  Widget page, {
  Duration duration = const Duration(milliseconds: 260),
  Duration reverseDuration = const Duration(milliseconds: 200),
  bool opaque = true,
  Color? barrierColor,
  bool animate = false,
}) {
  return PageRouteBuilder<T>(
    opaque: opaque,
    barrierColor: barrierColor,
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (_, animation, _, child) =>
        animate ? FadeTransition(opacity: animation, child: child) : child,
    transitionDuration: animate ? duration : Duration.zero,
    reverseTransitionDuration: animate ? reverseDuration : Duration.zero,
  );
}
