import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nita/core/constants/app_constants.dart';
import 'package:nita/core/localization/language_provider.dart';
import 'package:nita/core/ui/responsive.dart';
import 'package:nita/widgets/nav_bar_icons.dart';

/// Navigation destination entry shared by the mobile/tablet bottom nav and
/// the desktop top navigation bar.
class AppNavItem {
  final IconData icon;
  final IconData activeIcon;
  final String labelKey;

  const AppNavItem(this.icon, this.activeIcon, this.labelKey);
}

/// Floating warm-parchment pill bottom navigation bar with five outline-icon
/// tab entries, subtle frosted blur, soft rim border, and warm sienna active
/// state.
class AppBottomNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;
  const AppBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  static const Color _pillFill = AppColors.parchment;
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
    final pillRadius = BorderRadius.circular(36);

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: pillRadius,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.warmDark.withValues(alpha: 0.15),
                    blurRadius: 22,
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
                  filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _pillFill.withValues(alpha: 0.96),
                      borderRadius: pillRadius,
                      border: Border.all(
                        color: _pillBorder,
                        width: 1.2,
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

                                return GestureDetector(
                                  onTap: () => onTap(i),
                                  behavior: HitTestBehavior.opaque,
                                  // 48px+ tap target for elderly visitors.
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    curve: Curves.easeOutCubic,
                                    constraints: const BoxConstraints(
                                      minHeight: 54,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 6,
                                      horizontal: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: active
                                          ? _activeAccent
                                          : (hovered
                                                ? AppColors.warmDark.withValues(
                                                    alpha: 0.05,
                                                  )
                                                : Colors.transparent),
                                      borderRadius: BorderRadius.circular(28),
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
                                          size: 22,
                                          color: itemColor,
                                        ),
                                        const SizedBox(height: 4),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 2,
                                          ),
                                          child: Text(
                                            lang.t(item.labelKey),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontFamily: 'Inter',
                                              fontSize: 11,
                                              height: 1.15,
                                              color: itemColor,
                                              fontWeight: active
                                                  ? FontWeight.w700
                                                  : FontWeight.w400,
                                            ),
                                          ),
                                        ),
                                      ],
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
    );
  }
}
