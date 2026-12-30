part of 'home_page.dart';

/// Smooth, fast, entrance-only tab switcher that preserves the full state and
/// scroll position of every visited tab (just like [IndexedStack]).
///
/// - No outgoing/exit transition: the previous tab hides immediately so pages
///   never slide across or double-expose over each other.
/// - Every visit to a tab plays a crisp, modern GPU-composited in-animation
///   ([AppMotion.tabSwitchEnter] fade + subtle vertical settle).
/// - Keyboard-initiated tab jumps (`instant: true`) switch with zero animation.
/// - Reduced motion drops vertical movement and uses a gentle opacity fade-in.
/// - A tab's scroll reset happens while it is offstage ([onTabHidden]), never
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
      value: initialValue,
    );
    _controllers[index] = ctrl;
    _fade[index] = CurvedAnimation(
      parent: ctrl,
      curve: Curves.easeOutCubic,
    );
    _rise[index] = CurvedAnimation(
      parent: ctrl,
      curve: AppMotion.easeOut,
    );
  }

  @override
  void didUpdateWidget(covariant _AnimatedTabStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = widget.selectedIndex;
    final prev = oldWidget.selectedIndex;
    if (next == prev) return;

    final instant = widget.instant;
    _ensureController(next, initialValue: instant ? 1.0 : 0.0);

    // Hide all inactive tabs immediately (no exit transition) and reset the
    // previous tab's scroll while it is offstage.
    for (int i = 0; i < widget.tabCount; i++) {
      if (i == next) continue;
      final c = _controllers[i];
      if (c != null && c.value != 0.0) {
        c.value = 0.0;
      }
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.selectedIndex == prev) return;
      widget.onTabHidden?.call(prev);
    });

    final nextCtrl = _controllers[next]!;
    if (instant) {
      nextCtrl.value = 1.0;
    } else {
      nextCtrl.forward(from: 0.0);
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
    final fade = _fade[index]!;
    final rise = _rise[index]!;
    final isActive = index == widget.selectedIndex;

    return Offstage(
      key: ValueKey('tab-slot-$index'),
      offstage: !isActive,
      child: IgnorePointer(
        ignoring: !isActive,
        child: FadeTransition(
          opacity: fade,
          child: AnimatedBuilder(
            animation: rise,
            builder: (context, child) {
              final dy = reduce
                  ? 0.0
                  : (1.0 - rise.value) * AppMotion.pageEnterOffsetY;
              return Transform.translate(
                offset: Offset(0, dy),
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
