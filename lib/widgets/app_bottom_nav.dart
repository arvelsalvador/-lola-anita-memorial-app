import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nita/core/constants/app_constants.dart';
import 'package:nita/core/localization/language_provider.dart';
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

/// Floating paper capsule navigation with five icon-and-label destinations
/// and a sage active state.
class AppBottomNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;
  const AppBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  static const Color _pillFill = AppColors.paper;
  static const Color _pillBorder = AppColors.stoneBorder;
  static const Color _activeAccent = AppColors.sage;
  static const Color _inkBlack = AppColors.warmDark;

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
    final isWide = MediaQuery.sizeOf(context).width >= 1024;
    final pillRadius = BorderRadius.circular(isWide ? 96 : 30);

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.05,
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: isWide ? 1440 : 540),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: pillRadius,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.warmDark.withValues(
                        alpha: isWide ? 0.10 : 0.14,
                      ),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                    BoxShadow(
                      color: AppColors.warmDark.withValues(alpha: 0.06),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: pillRadius,
                  child: BackdropFilter(
                    filter: ImageFilter.blur(
                      sigmaX: isWide ? 8 : 18,
                      sigmaY: isWide ? 8 : 18,
                    ),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isWide ? 8 : 4,
                        vertical: isWide ? 14 : 4,
                      ),
                      decoration: BoxDecoration(
                        color: _pillFill.withValues(
                          alpha: isWide ? 0.99 : 0.96,
                        ),
                        borderRadius: pillRadius,
                        border: Border.all(
                          color: _pillBorder,
                          width: isWide ? 1.4 : 1.1,
                        ),
                      ),
                      child: Row(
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
                                  final itemColor = active
                                      ? AppColors.linen
                                      : _inkBlack;

                                  return PressableScale(
                                    pressedScale: 0.96,
                                    child: GestureDetector(
                                      onTap: () => onTap(i),
                                      behavior: HitTestBehavior.opaque,
                                      child: AnimatedContainer(
                                        duration: AppMotion.fast,
                                        curve: AppMotion.easeOut,
                                        constraints: BoxConstraints(
                                          minHeight: isWide ? 156 : 46,
                                        ),
                                        padding: EdgeInsets.symmetric(
                                          vertical: isWide ? 16 : 5,
                                          horizontal: isWide ? 8 : 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: active
                                              ? _activeAccent
                                              : (hovered
                                                    ? AppColors.warmDark
                                                          .withValues(
                                                            alpha: 0.05,
                                                          )
                                                    : Colors.transparent),
                                          borderRadius: BorderRadius.circular(
                                            isWide ? 86 : 24,
                                          ),
                                          border: Border.all(
                                            color: active
                                                ? _activeAccent
                                                : Colors.transparent,
                                            width: 0.9,
                                          ),
                                        ),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            NavBarIcon(
                                              index: i,
                                              size: isWide ? 48 : 19,
                                              color: itemColor,
                                            ),
                                            SizedBox(height: isWide ? 12 : 3),
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 2,
                                                  ),
                                              child: FittedBox(
                                                fit: BoxFit.scaleDown,
                                                child: Text(
                                                  lang.t(item.labelKey),
                                                  maxLines: 1,
                                                  softWrap: false,
                                                  style: TextStyle(
                                                    fontFamily: 'Inter',
                                                    fontSize: isWide
                                                        ? 32
                                                        : 10.5,
                                                    height: 1.15,
                                                    color: itemColor,
                                                    fontWeight: active
                                                        ? FontWeight.w700
                                                        : FontWeight.w500,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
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
            ),
          ),
        ),
      ),
    );
  }
}
