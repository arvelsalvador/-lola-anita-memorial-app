import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nita/core/constants/app_constants.dart';
import 'package:nita/core/localization/language_provider.dart';
import 'package:nita/core/ui/responsive.dart';
import 'package:nita/widgets/app_bottom_nav.dart';
import 'package:nita/widgets/language_toggle.dart';

/// Shared slim brand bar: leaf mark + "nanay anita" on the left,
/// optional desktop tab navigation in the center, and language toggle
/// (+ optional help & settings) on the right, with a soft fading gold
/// seam underneath.
///
/// - Splash uses `const AppBrandBar()` — brand + language only, no
///   settings gear, no visitor greeting.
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
  });

  /// Height of the interactive bar row (excluding the 1px gold seam).
  static double barHeightFor(BuildContext context) =>
      Responsive.isDesktop(context) ? 60 : 52;

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    final showDesktopNav =
        isDesktop && selectedNavIndex != null && onNavTap != null;
    final hasGreeting = greeting != null && greeting!.isNotEmpty;

    final brandGroup = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: AppColors.gold.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.gold.withValues(alpha: 0.35),
              width: 0.8,
            ),
          ),
          child: const Icon(
            Icons.eco,
            size: 16,
            color: AppColors.goldLight,
          ),
        ),
        const SizedBox(width: 9),
        Flexible(
          child: hasGreeting
              ? Semantics(
                  header: true,
                  label: greeting,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'nanay anita',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.6,
                          color: AppColors.gold,
                          fontFamily: 'Inter',
                          fontFamilyFallback: [
                            'Times New Roman',
                            'serif',
                          ],
                        ),
                      ),
                      Text(
                        greeting!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                          color: AppColors.goldLight,
                          fontFamily: 'Inter',
                          fontFamilyFallback: [
                            'Times New Roman',
                            'serif',
                          ],
                        ),
                      ),
                    ],
                  ),
                )
              : const Text(
                  'nanay anita',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                    color: AppColors.goldLight,
                    fontFamily: 'Inter',
                    fontFamilyFallback: [
                      'Times New Roman',
                      'serif',
                    ],
                  ),
                ),
        ),
      ],
    );

    final brandWidget = onHomeTap != null
        ? Semantics(
            button: true,
            label: homeTooltip ?? 'Pumunta sa Tahanan',
            child: Tooltip(
              message: homeTooltip ?? 'Pumunta sa Tahanan',
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(14),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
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
          )
        : brandGroup;

    final utilityActions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (onHelpTap != null) ...[
          Tooltip(
            message: helpTooltip ?? '',
            child: Material(
              color: Colors.transparent,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                customBorder: const CircleBorder(),
                mouseCursor: SystemMouseCursors.click,
                onTap: onHelpTap,
                child: const SizedBox(
                  width: 40,
                  height: 40,
                  child: Icon(
                    Icons.help_outline_rounded,
                    size: 20,
                    color: AppColors.goldLight,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
        ],
        const LanguageToggle(),
        if (onSettingsTap != null) ...[
          const SizedBox(width: 6),
          Tooltip(
            message: settingsTooltip ?? '',
            child: Material(
              color: Colors.transparent,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                customBorder: const CircleBorder(),
                mouseCursor: SystemMouseCursors.click,
                onTap: onSettingsTap,
                child: const SizedBox(
                  width: 40,
                  height: 40,
                  child: Icon(
                    Icons.settings_outlined,
                    size: 20,
                    color: AppColors.goldLight,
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
                constraints: const BoxConstraints(maxWidth: 240),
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
              utilityActions,
            ],
          );

    return Container(
      color: backgroundColor ?? AppColors.charcoal,
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: barHeightFor(context),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isDesktop ? 1320 : double.infinity,
                  ),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      isDesktop ? 24 : (onHomeTap != null ? 6 : 12),
                      0,
                      isDesktop ? 24 : 12,
                      0,
                    ),
                    child: rowContent,
                  ),
                ),
              ),
            ),
            Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    AppColors.gold.withValues(alpha: 0),
                    AppColors.gold.withValues(alpha: 0.55),
                    AppColors.gold.withValues(alpha: 0),
                  ],
                  stops: const [0.08, 0.5, 0.92],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Horizontal desktop navigation tabs styled in the warm charcoal & gold
/// memorial voice.
class _DesktopTopNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const _DesktopTopNav({
    required this.selectedIndex,
    required this.onTap,
  });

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
                builder: (context, hovered) => Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    mouseCursor: SystemMouseCursors.click,
                    hoverColor: AppColors.gold.withValues(alpha: 0.10),
                    focusColor: AppColors.gold.withValues(alpha: 0.18),
                    onTap: () => onTap(i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: active
                            ? AppColors.gold.withValues(alpha: 0.16)
                            : (hovered
                                  ? Colors.white.withValues(alpha: 0.06)
                                  : Colors.transparent),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: active
                              ? AppColors.gold.withValues(alpha: 0.42)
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
                              Icon(
                                active ? item.activeIcon : item.icon,
                                size: 17,
                                color: active
                                    ? AppColors.goldLight
                                    : (hovered
                                          ? AppColors.linen
                                          : AppColors.linen.withValues(
                                              alpha: 0.72,
                                            )),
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
                                      ? AppColors.goldLight
                                      : (hovered
                                            ? AppColors.linen
                                            : AppColors.linen.withValues(
                                                alpha: 0.78,
                                              )),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Container(
                            width: active ? 18 : 0,
                            height: 2,
                            decoration: BoxDecoration(
                              color: AppColors.gold,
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
          );
        }),
      ),
    );
  }
}
