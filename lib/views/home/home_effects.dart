part of 'home_page.dart';

/// Smooth, interruptible entrance for the active tab inside [IndexedStack]:
/// fades in with a subtle 6px rise using [AppMotion.easeOut] whenever a tab
/// becomes active, while keeping all tabs mounted so scroll positions and
/// state stay intact. Respects reduced motion.
class _TabTransitionPane extends StatefulWidget {
  final bool active;
  final Widget child;

  const _TabTransitionPane({required this.active, required this.child});

  @override
  State<_TabTransitionPane> createState() => _TabTransitionPaneState();
}

class _TabTransitionPaneState extends State<_TabTransitionPane>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.tab,
    value: widget.active ? 1.0 : 0.0,
  );
  late final Animation<double> _curved = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.easeOut,
  );

  @override
  void didUpdateWidget(covariant _TabTransitionPane oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) {
      if (animationsDisabled()) {
        _controller.value = 1.0;
      } else {
        _controller.forward(from: 0.0);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = AppMotion.reduceMotion(context);
    return AnimatedBuilder(
      animation: _curved,
      builder: (context, child) {
        final v = _curved.value;
        return Opacity(
          opacity: v,
          child: reduce
              ? child
              : Transform.translate(
                  offset: Offset(0, (1.0 - v) * 6.0),
                  child: child,
                ),
        );
      },
      child: widget.child,
    );
  }
}

/// Wraps a tappable card/button with subtle tactile press feedback
/// (`scale(0.97)` on pointer down) and soft hover highlight.
class _Pressable extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final BorderRadius borderRadius;

  const _Pressable({
    required this.child,
    required this.borderRadius,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final active = widgetOnTap != null;
    return PressableScale(
      enabled: active,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: borderRadius,
          mouseCursor: active
              ? SystemMouseCursors.click
              : SystemMouseCursors.basic,
          hoverColor: AppColors.gold.withValues(alpha: 0.06),
          onTap: widgetOnTap,
          child: child,
        ),
      ),
    );
  }

  VoidCallback? get widgetOnTap => onTap;
}

/// Subtle, non-blocking staggered entrance for Home story sections.
class _ScrollReveal extends StatelessWidget {
  final String id;
  final int index;
  final Widget child;
  final bool floatUp;

  const _ScrollReveal({
    super.key,
    required this.id,
    required this.index,
    required this.child,
    this.floatUp = false,
  });

  @override
  Widget build(BuildContext context) => RevealOnAppear(
    id: id,
    index: index,
    floatUp: floatUp,
    child: child,
  );
}

/// Subtle staggered entrance for memory cards (capped to the first 6 items).
class _StaggeredEntry extends StatelessWidget {
  final int index;
  final Widget child;

  const _StaggeredEntry({super.key, required this.index, required this.child});

  @override
  Widget build(BuildContext context) => RevealOnAppear(
    index: index,
    floatUp: true,
    animate: index < 6,
    child: child,
  );
}
