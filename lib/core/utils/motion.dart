import 'package:flutter/material.dart';

/// True when the OS requests reduced motion (e.g. Android "Remove
/// animations" / iOS "Reduce Motion").
///
/// Looping/decorative controllers (petals, glows, shimmers, pulses)
/// check this before calling `repeat()`/`forward()` so the memorial stays
/// still for visitors who need it to. Reads the platform dispatcher
/// (available in `initState`, unlike `MediaQuery.disableAnimationsOf`).
bool animationsDisabled() => WidgetsBinding
    .instance
    .platformDispatcher
    .accessibilityFeatures
    .disableAnimations;

/// Shared motion tokens aligned with Emil Kowalski's design-engineering
/// principles:
/// - Strong custom easing curves (never weak built-in curves or `easeIn`).
/// - Crisp durations under 300ms for UI interactions; asymmetric enter/exit
///   (exits are faster than enters).
/// - Never animate from `scale(0)` — start from `0.95` or higher with opacity.
/// - Respect OS reduced-motion preferences by dropping positional/scale motion
///   while keeping gentle opacity transitions for comprehension.
abstract final class AppMotion {
  // ── Custom curves ───────────────────────────────────────────────────────

  /// Strong ease-out for entering/exiting UI, buttons, popovers, and pages.
  /// Mirrors CSS `cubic-bezier(0.23, 1, 0.32, 1)`.
  static const Curve easeOut = Cubic(0.23, 1.0, 0.32, 1.0);

  /// Strong ease-in-out for on-screen movement and morphing indicators.
  /// Mirrors CSS `cubic-bezier(0.77, 0, 0.175, 1)`.
  static const Curve easeInOut = Cubic(0.77, 0.0, 0.175, 1.0);

  /// iOS-like drawer/sheet curve.
  /// Mirrors CSS `cubic-bezier(0.32, 0.72, 0, 1)`.
  static const Curve easeDrawer = Cubic(0.32, 0.72, 0.0, 1.0);

  // ── Durations (asymmetric enter / exit) ─────────────────────────────────

  /// Tactile button press feedback (`scale(0.97)`).
  static const Duration press = Duration(milliseconds: 140);

  /// Hover states, chips, pills, and small micro-interactions.
  static const Duration fast = Duration(milliseconds: 180);

  /// Tab cross-fades and compact state transitions (asymmetric enter / exit).
  static const Duration tab = Duration(milliseconds: 420);
  static const Duration tabExit = Duration(milliseconds: 120);

  /// Main page (bottom-nav tab) switch: fast, modern entrance-only glide + fade.
  static const Duration tabSwitchEnter = Duration(milliseconds: 220);
  static const Duration tabSwitchExit = Duration.zero;

  /// Subtle app/view mount entrance duration (non-blocking).
  static const Duration mount = Duration(milliseconds: 220);

  /// Gentle opacity-only duration used under OS reduced-motion preferences.
  static const Duration reducedFade = Duration(milliseconds: 160);

  /// Page entrance-only timing (no outgoing/reverse transition).
  static const Duration pageEnter = Duration(milliseconds: 220);
  static const Duration pageExit = Duration.zero;

  /// Fast shared-ground fade-in leaving the splash / entry screen.
  static const Duration splashHandoff = Duration(milliseconds: 240);

  /// Single unified first-visit choreography for the homepage hero & fold.
  static const Duration homeEntrance = Duration(milliseconds: 1300);

  /// Centered modal / dialog enter / exit.
  static const Duration modalEnter = Duration(milliseconds: 240);
  static const Duration modalExit = Duration(milliseconds: 180);

  /// Full-screen photo/lightbox overlay enter / exit.
  static const Duration overlayEnter = Duration(milliseconds: 220);
  static const Duration overlayExit = Duration(milliseconds: 170);

  /// Mobile/tablet bottom-sheet slide enter / exit.
  static const Duration sheetEnter = Duration(milliseconds: 340);
  static const Duration sheetExit = Duration(milliseconds: 240);

  /// Subtle content entrance duration (non-blocking).
  static const Duration reveal = Duration(milliseconds: 260);

  /// Subtle vertical settle distance (in logical pixels) for page entrances.
  static const double pageEnterOffsetY = 10.0;

  /// Default active-press scale for interactive buttons and cards.
  static const double pressScale = 0.97;

  /// Modal / dialog starting scale (never 0).
  static const double modalBeginScale = 0.95;

  /// Subtle page enter / exit scale factors (never 0; GPU-composited only).
  static const double pageBeginScale = 0.96;
  static const double pageRecedeScale = 0.98;

  /// Bottom-sheet animation style using the iOS drawer curve.
  static AnimationStyle sheetAnimationStyle(BuildContext context) {
    if (reduceMotion(context)) {
      return const AnimationStyle(
        duration: Duration(milliseconds: 160),
        reverseDuration: Duration(milliseconds: 120),
        curve: Curves.easeOut,
        reverseCurve: Curves.easeOut,
      );
    }
    return const AnimationStyle(
      duration: sheetEnter,
      reverseDuration: sheetExit,
      curve: easeDrawer,
      reverseCurve: easeOut,
    );
  }

  /// True when either the platform dispatcher or MediaQuery requests reduced
  /// motion.
  static bool reduceMotion(BuildContext context) {
    return animationsDisabled() ||
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false);
  }

  static Widget _scaleFadeTransitionBuilder(
    BuildContext context,
    Animation<double> animation,
    Widget child, {
    required double beginScale,
  }) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: easeOut,
      reverseCurve: easeOut,
    );
    if (reduceMotion(context)) {
      return FadeTransition(opacity: curved, child: child);
    }
    final scale = Tween<double>(begin: beginScale, end: 1.0).animate(curved);
    return FadeTransition(
      opacity: curved,
      child: ScaleTransition(
        scale: scale,
        alignment: Alignment.center,
        child: child,
      ),
    );
  }

  /// Centered modal transition: fades in while scaling gently from `0.95` to
  /// `1.0` with [easeOut]. Under reduced motion, uses a crisp opacity fade.
  static Widget modalTransitionBuilder(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _scaleFadeTransitionBuilder(
    context,
    animation,
    child,
    beginScale: modalBeginScale,
  );

  /// Overlay/photo-viewer transition: fades in while scaling subtly from
  /// `0.96` to `1.0` with [easeOut].
  static Widget overlayTransitionBuilder(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _scaleFadeTransitionBuilder(
    context,
    animation,
    child,
    beginScale: 0.96,
  );

  /// Fast, modern entrance-only page animation using [easeOut] and
  /// GPU-composited transforms/opacity only:
  /// - Incoming route (`animation`): fades in and settles gently upward
  ///   ([pageEnterOffsetY] → `0`), with no outgoing/receding transition on the
  ///   previous route.
  /// - Under reduced motion, drops positional movement and keeps a crisp
  ///   opacity fade-in.
  static Widget pageTransitionBuilder(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final fade = animation.drive(CurveTween(curve: Curves.easeOutCubic));

    if (reduceMotion(context)) {
      return FadeTransition(opacity: fade, child: child);
    }

    final glide = animation.drive(CurveTween(curve: easeOut));

    return FadeTransition(
      opacity: fade,
      child: AnimatedBuilder(
        animation: glide,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, (1.0 - glide.value) * pageEnterOffsetY),
          child: child,
        ),
        child: child,
      ),
    );
  }
}
