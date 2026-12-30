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
///
/// Glitch-safety rules:
/// - The widget tree around each tab is structurally identical in every
///   frame (transforms collapse to identity instead of being removed), so a
///   tab's subtree is never unmounted/remounted at the start or end of a
///   transition.
/// - The incoming tab is always painted on top of the outgoing one.
/// - The outgoing tab fades out fast from the start (flipped curve) instead
///   of lingering fully opaque and then popping away.
/// - A tab's scroll reset happens while it is hidden ([onTabHidden]), never
///   on a visible frame.
class _AnimatedTabStack extends StatefulWidget {
  final int selectedIndex;
  final int tabCount;
  final Set<int> visitedTabs;
  final bool instant;
  final Widget Function(int index) itemBuilder;
  final ValueChanged<int>? onTabHidden;

  const _AnimatedTabStack({
    required this.selectedIndex,
    required this.tabCount,
    required this.visitedTabs,
    required this.instant,
    required this.itemBuilder,
    this.onTabHidden,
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
  // Opacity and movement use separate curves: opacity is a "fade-through"
  // (incoming waits a beat for the outgoing tab to clear, so the two pages
  // never double-expose), while the rise runs over the full duration.
  late final List<CurvedAnimation?> _fade = List.filled(
    widget.tabCount,
    null,
  );
  late final List<CurvedAnimation?> _rise = List.filled(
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
      duration: AppMotion.tabSwitchEnter,
      reverseDuration: AppMotion.tabSwitchExit,
      value: initialValue,
    );
    ctrl.addStatusListener((status) {
      if (status == AnimationStatus.dismissed && mounted) {
        setState(() {});
        // Reset after the tab has gone offstage so the jump is never seen
        // (and never runs during a build phase).
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          final c = _controllers[index];
          if (c == null || !c.isDismissed) return;
          widget.onTabHidden?.call(index);
        });
      }
    });
    _controllers[index] = ctrl;
    _fade[index] = CurvedAnimation(
      parent: ctrl,
      // Soft S-curve: the page eases into view with no abrupt first frame.
      curve: const Interval(0.2, 1.0, curve: Curves.easeInOutSine),
      // Flipped so the outgoing tab starts clearing immediately and glides
      // out, instead of staying opaque and vanishing on the last frame.
      reverseCurve: Curves.easeOutCubic.flipped,
    );
    _rise[index] = CurvedAnimation(
      parent: ctrl,
      curve: Curves.easeOutCubic,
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
    for (final c in [..._fade, ..._rise]) {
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
    Widget slot(int i) => widget.visitedTabs.contains(i)
        ? _buildTabSlot(context, i, reduce)
        : SizedBox.shrink(key: ValueKey('tab-slot-$i'));
    // Active tab last so it paints above the fading-out tab. Slots are keyed,
    // so reordering moves them without losing state.
    return Stack(
      fit: StackFit.expand,
      children: [
        for (int i = 0; i < widget.tabCount; i++)
          if (i != widget.selectedIndex) slot(i),
        slot(widget.selectedIndex),
      ],
    );
  }

  Widget _buildTabSlot(BuildContext context, int index, bool reduce) {
    _ensureController(
      index,
      initialValue: index == widget.selectedIndex ? 1.0 : 0.0,
    );
    final ctrl = _controllers[index]!;
    final fade = _fade[index]!;
    final rise = _rise[index]!;
    final isActive = index == widget.selectedIndex;
    final isOffstage = !isActive && ctrl.isDismissed;

    return Offstage(
      key: ValueKey('tab-slot-$index'),
      offstage: isOffstage,
      child: IgnorePointer(
        ignoring: !isActive,
        child: FadeTransition(
          opacity: fade,
          child: AnimatedBuilder(
            animation: rise,
            builder: (context, child) {
              // Incoming tab rises a few pixels; outgoing tab only fades.
              // Translation only (no scale) so text and images stay crisp
              // and the cached layer never has to re-rasterize. The
              // transform collapses to identity rather than being removed,
              // so the subtree is never remounted.
              final v = (reduce || !isActive) ? 1.0 : rise.value;
              return Transform.translate(
                offset: Offset(0, (1.0 - v) * 16.0),
                child: child,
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

/// One choreographed beat driven by a shared homepage entrance controller.
///
/// Places a [RepaintBoundary] *inside* the opacity and transform layers so
/// complex painted children (botanical lilies, curved text, blurred bar
/// shadows) rasterize once and animate purely on the GPU compositor. Strips
/// its animation wrappers as soon as the parent controller completes, and
/// collapses to a gentle simultaneous opacity fade under reduced motion.
class _HomeEntranceBeat extends StatefulWidget {
  final Animation<double>? animation;
  final double begin;
  final double end;
  final double offsetY;
  final double beginScale;
  final Widget child;

  const _HomeEntranceBeat({
    required this.animation,
    required this.begin,
    required this.end,
    this.offsetY = 0,
    this.beginScale = 1.0,
    required this.child,
  });

  @override
  State<_HomeEntranceBeat> createState() => _HomeEntranceBeatState();
}

class _HomeEntranceBeatState extends State<_HomeEntranceBeat> {
  CurvedAnimation? _curved;
  CurvedAnimation? _reducedCurved;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _attach(widget.animation);
  }

  @override
  void didUpdateWidget(covariant _HomeEntranceBeat oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animation != widget.animation ||
        oldWidget.begin != widget.begin ||
        oldWidget.end != widget.end) {
      _detach(oldWidget.animation);
      _attach(widget.animation);
    }
  }

  void _attach(Animation<double>? anim) {
    if (anim == null || anim.status == AnimationStatus.completed) {
      _done = true;
      return;
    }
    _done = false;
    anim.addStatusListener(_onStatus);
    _curved = CurvedAnimation(
      parent: anim,
      curve: Interval(widget.begin, widget.end, curve: AppMotion.easeOut),
    );
    _reducedCurved = CurvedAnimation(
      parent: anim,
      curve: AppMotion.easeOut,
    );
  }

  void _detach(Animation<double>? anim) {
    anim?.removeStatusListener(_onStatus);
    _curved?.dispose();
    _curved = null;
    _reducedCurved?.dispose();
    _reducedCurved = null;
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && !_done && mounted) {
      setState(() => _done = true);
    }
  }

  @override
  void dispose() {
    _detach(widget.animation);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // One stable widget structure for the whole lifetime: when the entrance
    // finishes the wrappers settle to identity instead of being stripped, so
    // the child (top bar / bottom nav) is never remounted mid-session.
    final reduce = AppMotion.reduceMotion(context);
    final Animation<double> opacity = (_done || _curved == null)
        ? kAlwaysCompleteAnimation
        : (reduce ? _reducedCurved! : _curved!);
    final moves = !reduce && (widget.offsetY != 0 || widget.beginScale != 1.0);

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
