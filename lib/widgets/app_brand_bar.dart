import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nanay_anita/core/constants/app_constants.dart';
import 'package:nanay_anita/core/localization/language_provider.dart';
import 'package:nanay_anita/core/theme/app_design_tokens.dart';
import 'package:nanay_anita/core/ui/responsive.dart';
import 'package:nanay_anita/core/utils/motion.dart';
import 'package:nanay_anita/widgets/app_bottom_nav.dart';
import 'package:nanay_anita/widgets/language_toggle.dart';
import 'package:nanay_anita/widgets/memorial_crest.dart';
import 'package:nanay_anita/widgets/nav_bar_icons.dart';
import 'package:nanay_anita/widgets/pressable_scale.dart';
import 'package:nanay_anita/widgets/top_bar_icons.dart';

/// Shared top bar: "Nanay Anita" + optional visitor greeting on the left,
/// optional desktop tab navigation in the center, and softly raised circular
/// utility actions (guide book, globe language switcher, menu) on the right.
///
/// - Splash uses `const AppBrandBar()` — brand + language only, no
///   menu icon, no visitor greeting.
/// - Home passes `greeting`, `onSettingsTap`, `selectedNavIndex`, and
///   `onNavTap` so desktop viewports render the five tabs in the top bar
///   instead of relying on a mobile bottom bar.
class AppBrandBar extends StatelessWidget {
  final String? greeting;
  final VoidCallback? onSettingsTap;
  final String? settingsTooltip;

  /// Optional help entry (the first-run guide). Omitted on the splash, where
  /// there is no app to explain yet.
  final VoidCallback? onHelpTap;
  final String? helpTooltip;

  /// Optional tap handler for the brand group (leaf + title + greeting) on the left.
  /// When provided, tapping navigates to the home tab.
  final VoidCallback? onHomeTap;
  final String? homeTooltip;

  /// Optional desktop navigation wiring: when both are set and the viewport is
  /// desktop (`>= 1024px`), the five memorial tabs render horizontally in the
  /// center of the top bar.
  final int? selectedNavIndex;
  final ValueChanged<int>? onNavTap;

  /// Optional fill override. The Pakikiramay tab passes a translucent warm
  /// brown on mobile/tablet so the fixed gradient shows through; everything
  /// else keeps the default charcoal.
  final Color? backgroundColor;

  /// Whether to draw the bottom hairline border. Disabled on the Home tab so
  /// the bar blends seamlessly into the top fade of the memorial hero.
  final bool showBottomBorder;

  /// Uses the floating paper treatment reserved for the homepage shell.
  final bool floatingHomeStyle;

  /// Frames the utility controls during the homepage top-bar guide step.
  final bool highlightUtilityActions;
  /// Skips the frosted backdrop pass while the homepage content is moving.
  final bool isScrolling;

  const AppBrandBar({
    super.key,
    this.greeting,
    this.onSettingsTap,
    this.settingsTooltip,
    this.onHelpTap,
    this.helpTooltip,
    this.onHomeTap,
    this.homeTooltip,
    this.selectedNavIndex,
    this.onNavTap,
    this.backgroundColor,
    this.showBottomBorder = true,
    this.floatingHomeStyle = false,
    this.highlightUtilityActions = false,
    this.isScrolling = false,
  });

  /// Height of the interactive bar row.
  static double barHeightFor(BuildContext context) =>
      Responsive.isDesktop(context) ? 82 : 72;

  static const Color _barFill = AppColors.paper;
  static const Color _barOutline = AppColors.cardOutline;
  static const Color _buttonFill = AppColors.paper;
  static const Color _activeGreen = AppColors.botanicalGreen;
  static const Color _inkPrimary = AppColors.warmDark;
  static const Color _iconColor = AppColors.iconBrown;

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    final showDesktopNav =
        isDesktop && selectedNavIndex != null && onNavTap != null;
    final hasGreeting = greeting != null && greeting!.isNotEmpty;
    final compactHomeBar = floatingHomeStyle && !isDesktop;
    final btnSize = isDesktop ? 44.0 : 42.0;
    final btnGap = isDesktop ? 10.0 : 8.0;

    final Widget brandGroup;
    if (floatingHomeStyle) {
      final markSize = isDesktop ? 42.0 : 38.0;
      brandGroup = Semantics(
        header: true,
        label: greeting ?? 'Nanay Anita',
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: markSize,
              height: markSize,
              decoration: BoxDecoration(
                color: AppColors.cream,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.sage.withValues(alpha: 0.24),
                  width: 0.8,
                ),
              ),
              child: ClipOval(
                child: Center(
                  child: MemorialCrest(
                    size: markSize - 4,
                    compact: true,
                  ),
                ),
              ),
            ),
            SizedBox(width: isDesktop ? 10 : 8),
            Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Nanay Anita',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'PlayfairDisplay',
                      fontSize: isDesktop ? 18 : 16,
                      fontWeight: FontWeight.w600,
                      height: 1.1,
                      letterSpacing: -0.2,
                      color: AppColors.warmDeep,
                    ),
                  ),
                  const SizedBox(height: 2),
                  SizedBox(
                    height: 13,
                    child: hasGreeting
                        ? Text(
                            greeting!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 10.5,
                              fontWeight: FontWeight.w400,
                              height: 1.2,
                              color: AppColors.warmMid,
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    } else if (hasGreeting) {
      brandGroup = Semantics(
        header: true,
        label: greeting,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Nanay Anita',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: isDesktop ? 14.5 : 13.5,
                fontWeight: FontWeight.w600,
                height: 1.2,
                letterSpacing: 0.1,
                color: _activeGreen,
                fontFamily: 'Inter',
              ),
            ),
            const SizedBox(height: 2),
            Text(
              greeting!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: isDesktop ? 24 : 21.5,
                fontWeight: FontWeight.w700,
                height: 1.15,
                letterSpacing: -0.4,
                color: _inkPrimary,
                fontFamily: 'Inter',
              ),
            ),
          ],
        ),
      );
    } else {
      brandGroup = Text(
        'Nanay Anita',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: isDesktop ? 21 : 18,
          fontWeight: FontWeight.w600,
          height: 1.15,
          letterSpacing: -0.3,
          color: _inkPrimary,
          fontFamily: 'Inter',
        ),
      );
    }

    final brandWidget = onHomeTap != null
        ? PressableScale(
            child: Semantics(
              button: true,
              label: homeTooltip ?? 'Pumunta sa Tahanan',
              child: Tooltip(
                message: homeTooltip ?? 'Pumunta sa Tahanan',
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    mouseCursor: SystemMouseCursors.click,
                    onTap: onHomeTap,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 4,
                      ),
                      child: brandGroup,
                    ),
                  ),
                ),
              ),
            ),
          )
        : brandGroup;

    final utilityItems = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (onHelpTap != null) ...[
          PressableScale(
            child: Tooltip(
              message: helpTooltip ?? '',
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.warmDark.withValues(alpha: 0.09),
                      blurRadius: 14,
                      spreadRadius: -1,
                      offset: const Offset(0, 5),
                    ),
                    BoxShadow(
                      color: AppColors.warmDark.withValues(alpha: 0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 1.5),
                    ),
                  ],
                ),
                child: Material(
                  elevation: 0,
                  surfaceTintColor: Colors.transparent,
                  color: _buttonFill,
                  shape: CircleBorder(side: AppBorders.hairlineSide),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    mouseCursor: SystemMouseCursors.click,
                    onTap: onHelpTap,
                    child: SizedBox(
                      width: btnSize,
                      height: btnSize,
                      child: Center(
                        child: Icon(
                          Icons.help_outline_rounded,
                          size: isDesktop ? 23 : 20,
                          color: _iconColor,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: btnGap),
        ],
        const LanguageToggle(),
        if (onSettingsTap != null) ...[
          SizedBox(width: btnGap),
          PressableScale(
            child: Tooltip(
              message: settingsTooltip ?? '',
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.warmDark.withValues(alpha: 0.09),
                      blurRadius: 14,
                      spreadRadius: -1,
                      offset: const Offset(0, 5),
                    ),
                    BoxShadow(
                      color: AppColors.warmDark.withValues(alpha: 0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 1.5),
                    ),
                  ],
                ),
                child: Material(
                  elevation: 0,
                  surfaceTintColor: Colors.transparent,
                  color: _buttonFill,
                  shape: CircleBorder(side: AppBorders.hairlineSide),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    mouseCursor: SystemMouseCursors.click,
                    onTap: onSettingsTap,
                    child: SizedBox(
                      width: btnSize,
                      height: btnSize,
                      child: Center(
                        child: TopBarMenuIcon(
                          size: isDesktop ? 22 : 19,
                          color: _iconColor,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
    final utilityActions = highlightUtilityActions
        ? Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(isDesktop ? 30 : 28),
              border: Border.all(color: AppColors.paleGold, width: 2),
            ),
            child: utilityItems,
          )
        : utilityItems;

    final rowContent = showDesktopNav
        ? Row(
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 260),
                child: brandWidget,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Center(
                  child: _DesktopTopNav(
                    selectedIndex: selectedNavIndex!,
                    onTap: onNavTap!,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              utilityActions,
            ],
          )
        : Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(child: brandWidget),
              SizedBox(width: compactHomeBar ? 8 : 12),
              utilityActions,
            ],
          );

    if (floatingHomeStyle) {
      final outerInset = Responsive.horizontalPadding(context) / 2;
      final innerInset = Responsive.isMobile(context)
          ? 8.0
          : Responsive.horizontalPadding(context) * 0.75;
      final surfaceRadius = isDesktop ? 24.0 : 22.0;
      final highContrast = MediaQuery.highContrastOf(context);
      final paddedRow = Padding(
        padding: EdgeInsets.symmetric(horizontal: innerInset),
        child: rowContent,
      );

      return SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(outerInset, 6, outerInset, 6),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: Responsive.contentMaxWidth(context),
              ),
              child: SizedBox(
                width: double.infinity,
                height: barHeightFor(context) - 12,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(surfaceRadius),
                    boxShadow: AppShadows.floating,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(surfaceRadius),
                    child: RepaintBoundary(
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (!highContrast && !isScrolling)
                            BackdropFilter(
                              filter: ImageFilter.blur(
                                sigmaX: 14,
                                sigmaY: 14,
                              ),
                              child: const SizedBox.expand(),
                            ),
                          DecoratedBox(
                            key: const ValueKey('brand-bar-foreground'),
                            decoration: AppDecorations.frostedChrome(
                              radius: surfaceRadius,
                              highContrast: highContrast,
                              boxShadow: const [],
                            ),
                            child: paddedRow,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return CustomPaint(
      painter: CurvedTopBarPainter(
        cornerRadius: isDesktop ? 24.0 : 26.0,
        fillColor: backgroundColor ?? _barFill,
        outlineColor: _barOutline,
        showBottomBorder: showBottomBorder,
      ),
      child: RepaintBoundary(
        child: SafeArea(
          bottom: false,
          child: SizedBox(
            height: barHeightFor(context),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: isDesktop
                      ? Responsive.contentMaxWidth(context)
                      : double.infinity,
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    isDesktop
                        ? (onHomeTap != null ? 26 : 32)
                        : (onHomeTap != null ? 14 : 20),
                    0,
                    isDesktop ? 32 : (onSettingsTap != null ? 12 : 20),
                    0,
                  ),
                  child: rowContent,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CurvedTopBarPainter extends CustomPainter {
  final double cornerRadius;
  final Color fillColor;
  final Color outlineColor;
  final bool showBottomBorder;

  const CurvedTopBarPainter({
    required this.cornerRadius,
    required this.fillColor,
    required this.outlineColor,
    required this.showBottomBorder,
  });

  static const double _strokeWidth = 1.0;

  Path _buildBottomContour(Size size, {double inset = 0.0}) {
    final w = size.width;
    final h = size.height;
    final r = cornerRadius.clamp(0.0, h * 0.45);
    final innerR = (r - inset).clamp(0.0, h * 0.45);

    return Path()
      ..moveTo(inset, 0)
      ..lineTo(inset, h - r)
      ..arcToPoint(
        Offset(r, h - inset),
        radius: Radius.circular(innerR),
        clockwise: false,
      )
      ..lineTo(w - r, h - inset)
      ..arcToPoint(
        Offset(w - inset, h - r),
        radius: Radius.circular(innerR),
        clockwise: false,
      )
      ..lineTo(w - inset, 0);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final fillPath = Path.from(_buildBottomContour(size))..close();

    if (showBottomBorder) {
      // Soft ambient downward drop shadow following the curved bottom edge.
      canvas.save();
      canvas.translate(0, 3);
      canvas.drawPath(
        fillPath,
        Paint()
          ..color = AppColors.warmDark.withValues(alpha: 0.08)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
      canvas.restore();

      // Gentle contact shadow right under the edge.
      canvas.save();
      canvas.translate(0, 1);
      canvas.drawPath(
        fillPath,
        Paint()
          ..color = AppColors.warmDark.withValues(alpha: 0.025)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      );
      canvas.restore();
    }

    // Warm paper fill.
    canvas.drawPath(
      fillPath,
      Paint()
        ..color = fillColor
        ..style = PaintingStyle.fill
        ..isAntiAlias = true,
    );

    if (showBottomBorder) {
      // Delicate hairline outline inset inside the rounded contour.
      final strokeContour = _buildBottomContour(size, inset: _strokeWidth / 2);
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
  }

  @override
  bool shouldRepaint(covariant CurvedTopBarPainter oldDelegate) =>
      oldDelegate.cornerRadius != cornerRadius ||
      oldDelegate.fillColor != fillColor ||
      oldDelegate.outlineColor != outlineColor ||
      oldDelegate.showBottomBorder != showBottomBorder;
}

/// Horizontal desktop navigation tabs styled in the warm parchment & sienna
/// memorial voice.
class _DesktopTopNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const _DesktopTopNav({required this.selectedIndex, required this.onTap});

  static const Color _activeInk = AppColors.botanicalGreen;
  static const Color _mutedInk = AppColors.iconBrown;

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final items = AppBottomNav.items;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(items.length, (i) {
          final item = items[i];
          final active = selectedIndex == i;
          final label = lang.t(item.labelKey);

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Semantics(
              button: true,
              selected: active,
              label: label,
              child: HoverBuilder(
                builder: (context, hovered) => PressableScale(
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      mouseCursor: SystemMouseCursors.click,
                      hoverColor: _activeInk.withValues(alpha: 0.06),
                      focusColor: _activeInk.withValues(alpha: 0.12),
                      onTap: () {
                        if (!active) AppMotion.selectionHaptic();
                        onTap(i);
                      },
                      child: AnimatedContainer(
                        duration: AppMotion.fast,
                        curve: AppMotion.easeOut,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: active
                              ? _activeInk.withValues(alpha: 0.10)
                              : (hovered
                                    ? AppColors.warmDark.withValues(alpha: 0.04)
                                    : Colors.transparent),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: active
                                ? _activeInk.withValues(alpha: 0.28)
                                : Colors.transparent,
                            width: 0.8,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                NavBarIcon(
                                  index: i,
                                  size: 18,
                                  color: active
                                      ? _activeInk
                                      : (hovered
                                            ? AppColors.warmDark
                                            : _mutedInk),
                                ),
                                const SizedBox(width: 7),
                                Text(
                                  label,
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 14,
                                    fontWeight: active
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                    letterSpacing: 0.2,
                                    color: active
                                        ? _activeInk
                                        : (hovered
                                              ? AppColors.warmDark
                                              : _mutedInk),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            AnimatedContainer(
                              duration: AppMotion.tab,
                              curve: AppMotion.easeInOut,
                              width: active ? 28 : 0,
                              height: 3.5,
                              decoration: BoxDecoration(
                                color: _activeInk,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
