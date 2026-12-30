import 'package:flutter/widgets.dart';
import 'package:nanay_anita/core/utils/motion.dart';

/// Subtle tactile press feedback (`scale(0.97)` on pointer down) aligned with
/// Emil Kowalski's design-engineering philosophy:
/// - Interruptible `AnimatedScale` using [AppMotion.easeOut] at 140ms.
/// - Non-invasive: listens via [Listener] so it never steals tap/drag arenas
///   from nested `InkWell`, `ElevatedButton`, `OutlinedButton`, or `GestureDetector`.
/// - Respects reduced motion via [AppMotion.reduceMotion].
class PressableScale extends StatefulWidget {
  final Widget child;
  final double pressedScale;
  final bool enabled;
  final Alignment alignment;

  const PressableScale({
    super.key,
    required this.child,
    this.pressedScale = AppMotion.pressScale,
    this.enabled = true,
    this.alignment = Alignment.center,
  });

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || AppMotion.reduceMotion(context)) {
      return widget.child;
    }
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: AppMotion.press,
        curve: AppMotion.easeOut,
        alignment: widget.alignment,
        child: widget.child,
      ),
    );
  }
}
