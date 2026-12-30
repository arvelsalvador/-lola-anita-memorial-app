import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nanay_anita/core/constants/app_constants.dart';
import 'package:nanay_anita/core/localization/language_provider.dart';
import 'package:nanay_anita/core/theme/app_design_tokens.dart';
import 'package:nanay_anita/core/ui/responsive.dart';
import 'package:nanay_anita/core/utils/motion.dart';
import 'package:nanay_anita/widgets/nav_bar_icons.dart';
import 'package:nanay_anita/widgets/pressable_scale.dart';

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

  static const double barTop = 20.0;
  static const double cornerRadius = AppRadii.bar;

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

  static const double _strokeWidth = 1.0;

  Path _buildTopContour(Size size, {double inset = 0.0}) {
    final w = size.width;
    final h = size.height;
    final r = cornerRadius.clamp(0.0, w * 0.18);
    final innerR = (r - inset).clamp(0.0, w * 0.18);

    return Path()
      ..moveTo(inset, h)
      ..lineTo(inset, barTop + r)
      ..arcToPoint(
        Offset(r, barTop + inset),
        radius: Radius.circular(innerR),
        clockwise: true,
      )
      ..lineTo(w - r, barTop + inset)
      ..arcToPoint(
        Offset(w - inset, barTop + r),
        radius: Radius.circular(innerR),
        clockwise: true,
      )
      ..lineTo(w - inset, h);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final fillPath = Path.from(_buildTopContour(size))..close();

    // Soft ambient upward drop shadow mirroring AppBrandBar.
    canvas.save();
    canvas.translate(0, -3);
    canvas.drawPath(
      fillPath,
      Paint()
        ..color = AppColors.warmDark.withValues(alpha: 0.08)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.restore();

    // Gentle contact shadow right above the edge.
    canvas.save();
    canvas.translate(0, -1);
    canvas.drawPath(
      fillPath,
      Paint()
        ..color = AppColors.warmDark.withValues(alpha: 0.025)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
    );
    canvas.restore();

    // Warm paper fill.
    canvas.drawPath(
      fillPath,
      Paint()
        ..color = fillColor
        ..style = PaintingStyle.fill
        ..isAntiAlias = true,
    );

    // Delicate hairline outline inset inside the rounded contour.
    final strokeContour = _buildTopContour(size, inset: _strokeWidth / 2);
    canvas.drawPath(
      strokeContour,
      Paint()
        ..color = outlineColor.withValues(alpha: 0.50)
        ..style = PaintingStyle.stroke
        ..strokeWidth = _strokeWidth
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
