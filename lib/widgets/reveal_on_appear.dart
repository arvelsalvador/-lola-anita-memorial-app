import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:nita/core/utils/motion.dart';

const int kRevealInitialDelayMs = 20;
const int kRevealStaggerStepMs = 36;
const int kRevealMaxDelayMs = 210;
const Duration kRevealDuration = AppMotion.reveal;

/// Subtle, non-blocking entrance animation (opacity + 8px rise) using Emil
/// Kowalski's strong ease-out curve and short, capped stagger delays.
///
/// Uses a single [AnimationController] with an [Interval] rather than a
/// `Future.delayed`/`Timer` so disposal is deterministic and widget tests
/// never hit pending-timer assertions. Respects OS reduced-motion preferences
/// by rendering immediately without positional movement.
class RevealOnAppear extends StatefulWidget {
  final String? id;
  final int index;
  final Widget child;
  final bool floatUp;
  final Duration? delay;
  final Offset? beginOffset;
  final Duration duration;
  final bool animate;

  const RevealOnAppear({
    super.key,
    this.id,
    this.index = 0,
    required this.child,
    this.floatUp = false,
    this.delay,
    this.beginOffset,
    this.duration = kRevealDuration,
    this.animate = true,
  });

  @override
  State<RevealOnAppear> createState() => _RevealOnAppearState();
}

class _RevealOnAppearState extends State<RevealOnAppear>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  Animation<double>? _progress;

  @override
  void initState() {
    super.initState();
    if (!widget.animate || animationsDisabled()) return;

    final delayMs = widget.delay?.inMilliseconds ??
        math.min(
          kRevealInitialDelayMs + widget.index * kRevealStaggerStepMs,
          kRevealMaxDelayMs,
        );
    final animMs = widget.duration.inMilliseconds;
    final totalMs = math.max(1, delayMs + animMs);
    final beginInterval = (delayMs / totalMs).clamp(0.0, 0.85);

    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: totalMs),
    );
    _progress = CurvedAnimation(
      parent: _controller!,
      curve: Interval(beginInterval, 1.0, curve: AppMotion.easeOut),
    );
    _controller!.forward();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = _progress;
    if (progress == null || AppMotion.reduceMotion(context)) {
      return widget.child;
    }

    final offset = widget.beginOffset ??
        Offset(0, widget.floatUp ? 10.0 : 6.0);

    return AnimatedBuilder(
      animation: progress,
      builder: (context, child) {
        final v = progress.value;
        return Opacity(
          opacity: v,
          child: Transform.translate(
            offset: offset * (1.0 - v),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}
