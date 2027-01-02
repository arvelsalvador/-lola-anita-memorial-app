import 'package:flutter/material.dart';
import 'package:nanay_anita/core/utils/motion.dart';

/// One choreographed in-animation beat driven by a shared page entrance
/// controller (the same post-splash entrance wave used on the homepage).
///
/// Places a [RepaintBoundary] *inside* the opacity and transform layers so
/// complex painted children rasterize once and animate purely on the GPU
/// compositor. Synchronous with [animation] so replaying the controller from
/// `0.0` starts cleanly on frame 0 with no flash. Under OS reduced motion,
/// drops positional/scale movement and uses a gentle opacity fade.
class PageEntranceBeat extends StatefulWidget {
  final Animation<double>? animation;
  final double begin;
  final double end;
  final double offsetY;
  final double beginScale;
  final Widget child;

  const PageEntranceBeat({
    super.key,
    required this.animation,
    required this.begin,
    required this.end,
    this.offsetY = 0,
    this.beginScale = 1.0,
    required this.child,
  });

  @override
  State<PageEntranceBeat> createState() => _PageEntranceBeatState();
}

class _PageEntranceBeatState extends State<PageEntranceBeat> {
  // Keep opacity at alpha 1/255 (~0.004) while an active entrance is at 0.0:
  // completely invisible to the eye, yet prevents RenderAnimatedOpacity from
  // skipping paint() on Frame 1 so RepaintBoundary GPU textures rasterize
  // before motion begins (avoiding a mid-animation hitch/flicker).
  static final Animatable<double> _activeOpacityTween = Tween<double>(
    begin: 1 / 255,
    end: 1.0,
  );

  CurvedAnimation? _curved;
  CurvedAnimation? _reducedCurved;
  Animation<double>? _activeOpacity;
  Animation<double>? _activeReducedOpacity;
  Animation<double>? _parent;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _attach(widget.animation);
  }

  @override
  void didUpdateWidget(covariant PageEntranceBeat oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animation != widget.animation ||
        oldWidget.begin != widget.begin ||
        oldWidget.end != widget.end) {
      _detach();
      _attach(widget.animation);
    }
  }

  void _attach(Animation<double>? anim) {
    _parent = anim;
    if (anim == null) {
      _completed = true;
      return;
    }
    anim.addStatusListener(_onStatusChanged);
    if (anim.status == AnimationStatus.completed) {
      _completed = true;
      return;
    }
    _completed = false;
    _createCurves(anim);
  }

  void _createCurves(Animation<double> anim) {
    _disposeCurves();
    final curved = CurvedAnimation(
      parent: anim,
      curve: Interval(widget.begin, widget.end, curve: AppMotion.easeOut),
    );
    final reducedCurved = CurvedAnimation(
      parent: anim,
      curve: AppMotion.easeOut,
    );
    _curved = curved;
    _reducedCurved = reducedCurved;
    _activeOpacity = curved.drive(_activeOpacityTween);
    _activeReducedOpacity = reducedCurved.drive(_activeOpacityTween);
  }

  void _onStatusChanged(AnimationStatus status) {
    final parent = _parent;
    if (parent == null || !mounted) return;
    if (status == AnimationStatus.completed) {
      if (_completed) return;
      _completed = true;
      _disposeCurves();
      setState(() {});
    } else if (_completed) {
      _completed = false;
      _createCurves(parent);
      setState(() {});
    }
  }

  void _disposeCurves() {
    _curved?.dispose();
    _curved = null;
    _reducedCurved?.dispose();
    _reducedCurved = null;
    _activeOpacity = null;
    _activeReducedOpacity = null;
  }

  void _detach() {
    _parent?.removeStatusListener(_onStatusChanged);
    _parent = null;
    _disposeCurves();
  }

  @override
  void dispose() {
    _detach();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = AppMotion.reduceMotion(context);
    final Animation<double> fadeOpacity = _completed || _curved == null
        ? kAlwaysCompleteAnimation
        : (reduce ? _activeReducedOpacity! : _activeOpacity!);
    final Animation<double> motion = _completed || _curved == null
        ? kAlwaysCompleteAnimation
        : _curved!;
    final hasScale = widget.beginScale != 1.0;
    final moves = !_completed && !reduce && (widget.offsetY != 0 || hasScale);

    return FadeTransition(
      opacity: fadeOpacity,
      child: AnimatedBuilder(
        animation: motion,
        builder: (context, child) {
          if (!moves) {
            return Transform.translate(offset: Offset.zero, child: child);
          }
          final v = motion.value;
          final dy = widget.offsetY * (1.0 - v);
          if (!hasScale) {
            return Transform.translate(offset: Offset(0, dy), child: child);
          }
          final s = widget.beginScale + (1.0 - widget.beginScale) * v;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..translateByDouble(0.0, dy, 0.0, 1.0)
              ..scaleByDouble(s, s, 1.0, 1.0),
            child: child,
          );
        },
        child: RepaintBoundary(child: widget.child),
      ),
    );
  }
}
