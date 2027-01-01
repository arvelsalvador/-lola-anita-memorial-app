import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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

  /// Tab indicators, cross-fades, and compact state transitions (asymmetric
  /// enter / exit, kept under 300ms for snappy perceived responsiveness).
  static const Duration tab = Duration(milliseconds: 220);
  static const Duration tabExit = Duration(milliseconds: 140);

  /// Fires a subtle, safe selection haptic on meaningful UI commits
  /// (navigation tab switch, filter commit, language choice). No-op on
  /// platforms without haptics.
  static void selectionHaptic() {
    try {
      HapticFeedback.selectionClick().catchError((_) {});
    } catch (_) {
      // Haptics unavailable on desktop/web.
    }
  }

  /// Main page (bottom-nav tab) switch: instant (pages run their own
  /// choreographed in-animation instead of a tab transition).
  static const Duration tabSwitchEnter = Duration.zero;
  static const Duration tabSwitchExit = Duration.zero;

  /// Subtle app/view mount entrance duration (non-blocking).
  static const Duration mount = Duration(milliseconds: 220);

  /// Gentle opacity-only duration used under OS reduced-motion preferences.
  static const Duration reducedFade = Duration(milliseconds: 160);

  /// Route transitions are disabled — pages play their own in-animation.
  static const Duration pageEnter = Duration.zero;
  static const Duration pageExit = Duration.zero;

  /// Instant handoff leaving the splash / entry screen.
  static const Duration splashHandoff = Duration.zero;

  /// Single unified entrance choreography shared by the homepage and all pages.
  static const Duration homeEntrance = Duration(milliseconds: 1300);

  /// Centered modal / dialog enter / exit.
  static const Duration modalEnter = Duration(milliseconds: 240);
  static const Duration modalExit = Duration(milliseconds: 180);

  /// Full-screen photo/lightbox overlay enter / exit (no transition animation).
  static const Duration overlayEnter = Duration.zero;
  static const Duration overlayExit = Duration.zero;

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

  /// Overlay/photo-viewer transition: instant (no transition animation).
  static Widget overlayTransitionBuilder(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => child;

  /// Page route transition: instant (no transition animation; pages run their
  /// own choreographed in-animation instead).
  static Widget pageTransitionBuilder(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => child;
}
