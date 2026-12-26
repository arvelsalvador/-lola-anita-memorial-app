import 'package:flutter/material.dart';

const int kRevealInitialDelayMs = 75;
const int kRevealStaggerStepMs = 40;
const int kRevealMaxDelayMs = 400;
const Duration kRevealDuration = Duration(milliseconds: 400);

/// Pass-through wrapper that renders [child] immediately without entrance
/// animations.
class RevealOnAppear extends StatelessWidget {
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
  Widget build(BuildContext context) => child;
}
