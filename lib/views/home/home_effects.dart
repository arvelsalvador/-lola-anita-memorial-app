part of 'home_page.dart';

/// Instant tab switcher that preserves the state of every visited tab (like
/// [IndexedStack]) with no tab-switch transition animation — each page runs
/// its own choreographed in-animation instead.
///
/// A hidden tab's scroll reset happens while it is offstage ([onTabHidden]),
/// never on a visible frame.
class _AnimatedTabStack extends StatefulWidget {
  final int selectedIndex;
  final int tabCount;
  final Set<int> visitedTabs;
  final Widget Function(int index) itemBuilder;
  final ValueChanged<int>? onTabHidden;

  const _AnimatedTabStack({
    required this.selectedIndex,
    required this.tabCount,
    required this.visitedTabs,
    required this.itemBuilder,
    this.onTabHidden,
  });

  @override
  State<_AnimatedTabStack> createState() => _AnimatedTabStackState();
}

class _AnimatedTabStackState extends State<_AnimatedTabStack> {
  @override
  void didUpdateWidget(covariant _AnimatedTabStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = widget.selectedIndex;
    final prev = oldWidget.selectedIndex;
    if (next == prev) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.selectedIndex == prev) return;
      widget.onTabHidden?.call(prev);
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget slot(int i) => widget.visitedTabs.contains(i)
        ? _buildTabSlot(i)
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

  Widget _buildTabSlot(int index) {
    final isActive = index == widget.selectedIndex;

    return Offstage(
      key: ValueKey('tab-slot-$index'),
      offstage: !isActive,
      child: IgnorePointer(
        ignoring: !isActive,
        child: TickerMode(
          enabled: isActive,
          child: RepaintBoundary(child: widget.itemBuilder(index)),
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
