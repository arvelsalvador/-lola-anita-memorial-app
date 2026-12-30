part of 'home_page.dart';

/// Smooth, interruptible enter/exit tab switcher that preserves the full state
/// and scroll position of every visited tab (just like [IndexedStack]), while
/// animating both the outgoing tab and the incoming tab cleanly:
/// - Asymmetric timing: 200ms enter ([AppMotion.tab]), 150ms exit ([AppMotion.tabExit]).
/// - Symmetric GPU-composited path: fade + subtle 8px vertical shift + 0.99 scale.
/// - First visits to lazily-mounted tabs animate in cleanly instead of popping.
/// - Rapid tab taps retarget mid-flight without restarting or leaving ghosts.
/// - Keyboard-initiated tab jumps (`instant: true`) switch with zero animation.
/// - Reduced motion drops transform/scale and uses a gentle opacity crossfade.
class _AnimatedTabStack extends StatefulWidget {
  final int selectedIndex;
  final int tabCount;
  final Set<int> visitedTabs;
  final bool instant;
  final Widget Function(int index) itemBuilder;

  const _AnimatedTabStack({
    required this.selectedIndex,
    required this.tabCount,
    required this.visitedTabs,
    required this.instant,
    required this.itemBuilder,
  });

  @override
  State<_AnimatedTabStack> createState() => _AnimatedTabStackState();
}

class _AnimatedTabStackState extends State<_AnimatedTabStack>
    with TickerProviderStateMixin {
  late final List<AnimationController?> _controllers = List.filled(
    widget.tabCount,
    null,
  );
  late final List<CurvedAnimation?> _curved = List.filled(
    widget.tabCount,
    null,
  );

  @override
  void initState() {
    super.initState();
    _ensureController(widget.selectedIndex, initialValue: 1.0);
  }

  void _ensureController(int index, {required double initialValue}) {
    if (_controllers[index] != null) return;
    final ctrl = AnimationController(
      vsync: this,
      duration: AppMotion.tab,
      reverseDuration: AppMotion.tabExit,
      value: initialValue,
    );
    ctrl.addStatusListener((status) {
      if (status == AnimationStatus.dismissed && mounted) {
        setState(() {});
      }
    });
    _controllers[index] = ctrl;
    _curved[index] = CurvedAnimation(
      parent: ctrl,
      curve: AppMotion.easeOut,
      reverseCurve: AppMotion.easeOut,
    );
  }

  @override
  void didUpdateWidget(covariant _AnimatedTabStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = widget.selectedIndex;
    final prev = oldWidget.selectedIndex;
    if (next == prev) return;

    final isFirstVisit = _controllers[next] == null;
    final instant = widget.instant;
    _ensureController(next, initialValue: instant ? 1.0 : 0.0);

    if (instant) {
      for (int i = 0; i < widget.tabCount; i++) {
        final c = _controllers[i];
        if (c == null) continue;
        c.value = i == next ? 1.0 : 0.0;
      }
      return;
    }

    for (int i = 0; i < widget.tabCount; i++) {
      final c = _controllers[i];
      if (c == null) continue;
      if (i == next) {
        c.forward(from: isFirstVisit ? 0.0 : null);
      } else if (c.value > 0.0) {
        c.reverse();
      }
    }
  }

  @override
  void dispose() {
    for (final c in _curved) {
      c?.dispose();
    }
    for (final c in _controllers) {
      c?.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = AppMotion.reduceMotion(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        for (int i = 0; i < widget.tabCount; i++)
          if (!widget.visitedTabs.contains(i))
            SizedBox.shrink(key: ValueKey('tab-slot-$i'))
          else
            _buildTabSlot(context, i, reduce),
      ],
    );
  }

  Widget _buildTabSlot(BuildContext context, int index, bool reduce) {
    _ensureController(
      index,
      initialValue: index == widget.selectedIndex ? 1.0 : 0.0,
    );
    final ctrl = _controllers[index]!;
    final curved = _curved[index]!;
    final isActive = index == widget.selectedIndex;
    final isOffstage = !isActive && ctrl.isDismissed;

    return Offstage(
      key: ValueKey('tab-slot-$index'),
      offstage: isOffstage,
      child: IgnorePointer(
        ignoring: !isActive,
        child: FadeTransition(
          opacity: curved,
          child: reduce
              ? TickerMode(
                  enabled: isActive,
                  child: RepaintBoundary(child: widget.itemBuilder(index)),
                )
              : AnimatedBuilder(
                  animation: curved,
                  builder: (context, child) {
                    final v = curved.value;
                    if (v >= 0.999) return child!;
                    return Transform.translate(
                      offset: Offset(0, (1.0 - v) * 8.0),
                      child: Transform.scale(
                        scale: 0.99 + 0.01 * v,
                        alignment: Alignment.topCenter,
                        child: child,
                      ),
                    );
                  },
                  child: TickerMode(
                    enabled: isActive,
                    child: RepaintBoundary(child: widget.itemBuilder(index)),
                  ),
                ),
        ),
      ),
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
    final active = onTap != null;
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
          onTap: onTap,
          child: child,
        ),
      ),
    );
  }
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
