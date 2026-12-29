import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nita/core/constants/app_constants.dart';
import 'package:nita/core/localization/language_provider.dart';
import 'package:nita/core/theme/app_design_tokens.dart';
import 'package:nita/core/ui/responsive.dart';
import 'package:nita/core/utils/motion.dart';
import 'package:nita/widgets/nav_bar_icons.dart';
import 'package:nita/widgets/pressable_scale.dart';

/// Navigation destination entry shared by the mobile/tablet bottom nav and
/// the desktop top navigation bar.
class AppNavItem {
  final IconData icon;
  final IconData activeIcon;
  final String labelKey;

  const AppNavItem(this.icon, this.activeIcon, this.labelKey);
}

/// Docked parchment navigation bar with rounded top corners, an upward drop
/// shadow, crisp outline, and a top pill indicator for the active tab.
class AppBottomNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;
  const AppBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  static const Color _barFill = AppColors.paper;
  static const Color _barOutline = AppColors.cardOutline;
  static const Color _activeGreen = AppColors.botanicalGreen;
  static const Color _inactiveBrown = AppColors.warmDark;

  static const List<AppNavItem> items = [
    AppNavItem(Icons.home_outlined, Icons.home_rounded, 'nav_home'),
    AppNavItem(
      Icons.photo_library_outlined,
      Icons.photo_library_rounded,
      'nav_gallery',
    ),
    AppNavItem(
      Icons.people_alt_outlined,
      Icons.people_alt_rounded,
      'nav_family',
    ),
    AppNavItem(
      Icons.format_quote_outlined,
      Icons.format_quote_rounded,
      'nav_words',
    ),
    AppNavItem(
      Icons.local_fire_department_outlined,
      Icons.local_fire_department_rounded,
      'nav_condolences',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    const double barTop = 14.0;
    const double cornerRadius = AppRadii.bar;
    const double barBodyHeight = 66.0;

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.05,
      child: RepaintBoundary(
        child: SizedBox(
          width: double.infinity,
          height: barTop + barBodyHeight + bottomInset,
          child: CustomPaint(
            painter: const _RoundedBottomBarPainter(
              barTop: barTop,
              cornerRadius: cornerRadius,
              fillColor: _barFill,
              outlineColor: _barOutline,
            ),
            child: Padding(
              padding: EdgeInsets.only(top: barTop, bottom: bottomInset),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: List.generate(items.length, (i) {
                  final item = items[i];
                  final active = selectedIndex == i;

                  return Expanded(
                    child: Semantics(
                      button: true,
                      selected: active,
                      label: lang.t(item.labelKey),
                      child: HoverBuilder(
                        builder: (context, hovered) {
                          return PressableScale(
                            pressedScale: 0.94,
                            child: GestureDetector(
                              onTap: () => onTap(i),
                              behavior: HitTestBehavior.opaque,
                              child: _NavTab(
                                index: i,
                                label: lang.t(item.labelKey),
                                active: active,
                                hovered: hovered,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  final int index;
  final String label;
  final bool active;
  final bool hovered;

  const _NavTab({
    required this.index,
    required this.label,
    required this.active,
    required this.hovered,
  });

  @override
  Widget build(BuildContext context) {
    final fgColor = active
        ? AppBottomNav._activeGreen
        : (hovered ? AppColors.warmDark : AppBottomNav._inactiveBrown);

    return Column(
      mainAxisSize: MainAxisSize.max,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        const SizedBox(height: 1.5),
        AnimatedContainer(
          duration: AppMotion.fast,
          curve: AppMotion.easeOut,
          width: active ? 34 : 0,
          height: 4.5,
          decoration: BoxDecoration(
            color: active ? AppBottomNav._activeGreen : Colors.transparent,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(height: 8),
        NavBarIcon(
          index: index,
          size: 22,
          color: fgColor,
        ),
        const SizedBox(height: 5),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 11.5,
                height: 1.15,
                color: fgColor,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RoundedBottomBarPainter extends CustomPainter {
  final double barTop;
  final double cornerRadius;
  final Color fillColor;
  final Color outlineColor;

  const _RoundedBottomBarPainter({
    required this.barTop,
    required this.cornerRadius,
    required this.fillColor,
    required this.outlineColor,
  });

  Path _buildTopContour(Size size) {
    final w = size.width;
    final h = size.height;
    final r = cornerRadius.clamp(0.0, w * 0.18);

    return Path()
      ..moveTo(0, h)
      ..lineTo(0, barTop + r)
      ..arcToPoint(
        Offset(r, barTop),
        radius: Radius.circular(r),
        clockwise: true,
      )
      ..lineTo(w - r, barTop)
      ..arcToPoint(
        Offset(w, barTop + r),
        radius: Radius.circular(r),
        clockwise: true,
      )
      ..lineTo(w, h);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final contour = _buildTopContour(size);
    final fillPath = Path.from(contour)..close();

    // Soft ambient upward drop shadow.
    canvas.save();
    canvas.translate(0, -4);
    canvas.drawPath(
      fillPath,
      Paint()
        ..color = AppColors.warmDark.withValues(alpha: 0.14)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
    canvas.restore();

    // Tighter contact shadow along the top edge for clear elevation.
    canvas.save();
    canvas.translate(0, -1.5);
    canvas.drawPath(
      fillPath,
      Paint()
        ..color = AppColors.warmDark.withValues(alpha: 0.08)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.restore();

    // Warm parchment fill.
    canvas.drawPath(
      fillPath,
      Paint()
        ..color = fillColor
        ..style = PaintingStyle.fill
        ..isAntiAlias = true,
    );

    // Noticeable crisp outline following the rounded top corners.
    canvas.drawPath(
      contour,
      Paint()
        ..color = outlineColor.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..isAntiAlias = true,
    );
  }

  @override
  bool shouldRepaint(covariant _RoundedBottomBarPainter oldDelegate) =>
      oldDelegate.barTop != barTop ||
      oldDelegate.cornerRadius != cornerRadius ||
      oldDelegate.fillColor != fillColor ||
      oldDelegate.outlineColor != outlineColor;
}
