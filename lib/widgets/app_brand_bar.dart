import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nita/core/constants/app_constants.dart';
import 'package:nita/core/localization/language_provider.dart';
import 'package:nita/core/ui/responsive.dart';
import 'package:nita/core/utils/motion.dart';
import 'package:nita/widgets/app_bottom_nav.dart';
import 'package:nita/widgets/language_toggle.dart';
import 'package:nita/widgets/nav_bar_icons.dart';
import 'package:nita/widgets/pressable_scale.dart';
import 'package:nita/widgets/top_bar_icons.dart';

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
  });

  /// Height of the interactive bar row.
  static double barHeightFor(BuildContext context) =>
      Responsive.isDesktop(context) ? 72 : 56;

  static const Color _barFill = AppColors.cream;
  static const Color _buttonFill = AppColors.paper;
  static const Color _inkPrimary = AppColors.warmDark;
  static const Color _inkMuted = AppColors.warmDark;
  static const Color _iconColor = AppColors.warmDark;

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    final showDesktopNav =
        isDesktop && selectedNavIndex != null && onNavTap != null;
    final hasGreeting = greeting != null && greeting!.isNotEmpty;
    final btnSize = isDesktop ? 40.0 : 34.0;
    final btnGap = isDesktop ? 8.0 : 6.0;

    final brandGroup = hasGreeting
        ? Semantics(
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
                    fontSize: isDesktop ? 13 : 11.5,
                    fontWeight: FontWeight.w400,
                    height: 1.2,
                    letterSpacing: 0.1,
                    color: _inkMuted,
                    fontFamily: 'Inter',
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  greeting!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: isDesktop ? 20 : 16.5,
                    fontWeight: FontWeight.w600,
                    height: 1.15,
                    letterSpacing: -0.3,
                    color: _inkPrimary,
                    fontFamily: 'Inter',
                  ),
                ),
              ],
            ),
          )
        : Text(
            'Nanay Anita',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: isDesktop ? 20 : 17,
              fontWeight: FontWeight.w600,
              height: 1.15,
              letterSpacing: -0.3,
              color: _inkPrimary,
              fontFamily: 'Inter',
            ),
          );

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

    final utilityActions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (onHelpTap != null) ...[
          PressableScale(
            child: Tooltip(
              message: helpTooltip ?? '',
              child: Material(
                elevation: 3,
                shadowColor: AppColors.warmDark.withValues(alpha: 0.12),
                surfaceTintColor: Colors.transparent,
                color: _buttonFill.withValues(alpha: 0.86),
                shape: const CircleBorder(
                  side: BorderSide(color: AppColors.border, width: 1.0),
                ),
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
                        size: isDesktop ? 21 : 18,
                        color: _iconColor,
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
              child: Material(
                elevation: 3,
                shadowColor: AppColors.warmDark.withValues(alpha: 0.12),
                surfaceTintColor: Colors.transparent,
                color: _buttonFill.withValues(alpha: 0.86),
                shape: const CircleBorder(
                  side: BorderSide(color: AppColors.border, width: 1.0),
                ),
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
                        size: isDesktop ? 20 : 17.5,
                        color: _iconColor,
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
              const SizedBox(width: 12),
              utilityActions,
            ],
          );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor ?? _barFill,
        border: showBottomBorder
            ? const Border(
                bottom: BorderSide(color: AppColors.border, width: 1.0),
              )
            : null,
        boxShadow: showBottomBorder
            ? [
                BoxShadow(
                  color: AppColors.warmDark.withValues(alpha: 0.07),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: barHeightFor(context),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isDesktop ? 1320 : double.infinity,
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  isDesktop
                      ? (onHomeTap != null ? 18 : 24)
                      : (onHomeTap != null ? 14 : 20),
                  0,
                  isDesktop
                      ? (onSettingsTap != null ? 16 : 24)
                      : (onSettingsTap != null ? 12 : 20),
                  0,
                ),
                child: rowContent,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Horizontal desktop navigation tabs styled in the warm parchment & sienna
/// memorial voice.
class _DesktopTopNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const _DesktopTopNav({required this.selectedIndex, required this.onTap});

  static const Color _activeInk = AppColors.sage;
  static const Color _mutedInk = AppColors.muted;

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
                      onTap: () => onTap(i),
                      child: AnimatedContainer(
                        duration: AppMotion.fast,
                        curve: AppMotion.easeOut,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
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
                                  size: 17,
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
                                    fontSize: 13,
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
                            const SizedBox(height: 3),
                            AnimatedContainer(
                              duration: AppMotion.tab,
                              curve: AppMotion.easeInOut,
                              width: active ? 18 : 0,
                              height: 2,
                              decoration: BoxDecoration(
                                color: _activeInk,
                                borderRadius: BorderRadius.circular(2),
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
