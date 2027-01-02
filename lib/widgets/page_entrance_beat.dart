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
  CurvedAnimation? _curved;
  CurvedAnimation? _reducedCurved;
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
    _curved = CurvedAnimation(
      parent: anim,
      curve: Interval(widget.begin, widget.end, curve: AppMotion.easeOut),
    );
    _reducedCurved = CurvedAnimation(
      parent: anim,
      curve: AppMotion.easeOut,
    );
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
    final Animation<double> opacity = _completed || _curved == null
        ? kAlwaysCompleteAnimation
        : (reduce ? _reducedCurved! : _curved!);
    final moves =
        !_completed &&
        !reduce &&
        (widget.offsetY != 0 || widget.beginScale != 1.0);

    return FadeTransition(
      opacity: opacity,
      child: AnimatedBuilder(
        animation: opacity,
        builder: (context, child) {
          final v = moves ? opacity.value : 1.0;
          return Transform.translate(
            offset: Offset(0, widget.offsetY * (1.0 - v)),
            child: Transform.scale(
              scale: widget.beginScale + (1.0 - widget.beginScale) * v,
              alignment: Alignment.center,
              child: child,
            ),
          );
        },
        child: RepaintBoundary(child: widget.child),
      ),
    );
  }
}
