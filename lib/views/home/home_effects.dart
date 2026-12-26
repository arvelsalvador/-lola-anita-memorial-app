part of 'home_page.dart';

/// Wraps a tappable card/button without scale animation.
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
    return Material(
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
    );
  }

  VoidCallback? get widgetOnTap => onTap;
}

/// Renders [child] directly without entrance animation.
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
  Widget build(BuildContext context) => child;
}

/// Renders a list item directly without entrance animation.
class _StaggeredEntry extends StatelessWidget {
  final int index;
  final Widget child;

  const _StaggeredEntry({super.key, required this.index, required this.child});

  @override
  Widget build(BuildContext context) => child;
}
