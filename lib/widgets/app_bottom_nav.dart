import 'dart:ui' show ImageFilter;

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

/// Floating parchment navigation dock for the mobile and tablet home shell.
class AppBottomNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;
  final bool isScrolling;
  const AppBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onTap,
    this.isScrolling = false,
  });

  static const double barHeight = 68.0;
  static const double maxWidth = 500.0;
  static const double sideInset = 8.0;
  static const double bottomGap = 10.0;
  static const double cornerRadius = AppRadii.bar;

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
    final highContrast = MediaQuery.highContrastOf(context);

    final navRow = MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.05,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: List.generate(items.length, (i) {
            final item = items[i];
            final active = selectedIndex == i;
            final label = lang.t(item.labelKey);

            return Expanded(
              child: Semantics(
                button: true,
                selected: active,
                label: label,
                child: HoverBuilder(
                  builder: (context, hovered) => PressableScale(
                    pressedScale: 0.94,
                    child: Material(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        mouseCursor: SystemMouseCursors.click,
                        onTap: () {
                          if (!active) AppMotion.selectionHaptic();
                          onTap(i);
                        },
                        child: _NavTab(
                          index: i,
                          label: label,
                          active: active,
                          hovered: hovered,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );

    return SizedBox(
      width: double.infinity,
      height: barHeight + bottomInset + bottomGap,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            sideInset,
            0,
            sideInset,
            bottomInset + bottomGap,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: maxWidth),
            child: SizedBox(
              width: double.infinity,
              height: barHeight,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(cornerRadius),
                  boxShadow: AppShadows.floating,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(cornerRadius),
                  child: RepaintBoundary(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (!highContrast && !isScrolling)
                          BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                            child: const SizedBox.expand(),
                          ),
                        DecoratedBox(
                          key: const ValueKey('bottom-nav-foreground'),
                          decoration: AppDecorations.frostedChrome(
                            radius: cornerRadius,
                            highContrast: highContrast,
                            boxShadow: const [],
                          ),
                          child: Material(
                            type: MaterialType.transparency,
                            child: navRow,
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

    return AnimatedContainer(
      duration: AppMotion.tab,
      curve: AppMotion.easeOut,
      decoration: BoxDecoration(
        color: active
            ? AppBottomNav._activeGreen.withValues(alpha: 0.11)
            : (hovered
                  ? AppColors.warmDark.withValues(alpha: 0.04)
                  : Colors.transparent),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          NavBarIcon(index: index, size: 21, color: fgColor),
          const SizedBox(height: 4),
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
                  fontSize: 10.5,
                  height: 1.1,
                  letterSpacing: 0.1,
                  color: fgColor,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
