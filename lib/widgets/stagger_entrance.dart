import 'package:flutter/material.dart';
import 'package:nanay_anita/core/utils/motion.dart';

/// Staggered fade + rise entrance: fades a child in over the [begin]-[end]
/// slice of a shared parent animation, optionally rising from [offset].
class StaggerEntrance extends StatefulWidget {
  final Animation<double> controller;
  final double begin;
  final double end;
  final Offset offset;
  final Curve curve;
  final Widget child;

  const StaggerEntrance({
    super.key,
    required this.controller,
    required this.begin,
    required this.end,
    this.offset = Offset.zero,
    this.curve = AppMotion.easeOut,
    required this.child,
  });

  @override
  State<StaggerEntrance> createState() => _StaggerEntranceState();
}

class _StaggerEntranceState extends State<StaggerEntrance> {
  late CurvedAnimation _animation;

  @override
  void initState() {
    super.initState();
    _animation = _buildCurve();
  }

  CurvedAnimation _buildCurve() => CurvedAnimation(
    parent: widget.controller,
    curve: Interval(widget.begin, widget.end, curve: widget.curve),
  );

  @override
  void didUpdateWidget(covariant StaggerEntrance oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller ||
        oldWidget.begin != widget.begin ||
        oldWidget.end != widget.end ||
        oldWidget.curve != widget.curve) {
      _animation.dispose();
      _animation = _buildCurve();
    }
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduceMotion(context)) {
      return FadeTransition(opacity: _animation, child: widget.child);
    }
    return FadeTransition(
      opacity: _animation,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          final v = _animation.value;
          return Transform.translate(
            offset: widget.offset * (1 - v),
            child: child,
          );
        },
        child: widget.child,
      ),
    );
  }
}
