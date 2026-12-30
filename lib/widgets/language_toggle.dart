import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nanay_anita/core/utils/display_utils.dart';
import 'package:nanay_anita/core/constants/app_constants.dart';
import 'package:nanay_anita/core/localization/language_provider.dart';
import 'package:nanay_anita/core/ui/responsive.dart';
import 'package:nanay_anita/core/utils/motion.dart';
import 'package:nanay_anita/widgets/pressable_scale.dart';
import 'package:nanay_anita/widgets/top_bar_icons.dart';

/// Circular warm-ivory language switcher with a thin-stroke globe icon;
/// opens a modal sheet with the app's three languages.
class LanguageToggle extends StatelessWidget {
  const LanguageToggle({super.key});

  static const Color _iconColor = AppColors.iconBrown;
  static const Color _buttonFill = AppColors.paper;

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final code = DisplayUtils.languageCode(lang.language);
    final isDesktop = Responsive.isDesktop(context);
    final btnSize = isDesktop ? 44.0 : 42.0;

    return PressableScale(
      child: Semantics(
        button: true,
        label: '${lang.t('settings_language')} ($code)',
        child: Tooltip(
          message: '${lang.t('settings_language')} ($code)',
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
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                customBorder: const CircleBorder(),
                mouseCursor: SystemMouseCursors.click,
                onTap: () {
                  Responsive.showAdaptiveModal<void>(
                    context: context,
                    desktopMaxWidth: 380,
                    backgroundColor: AppColors.paper,
                    builder: (context) => const _LanguageSheet(),
                  );
                },
                child: SizedBox(
                  width: btnSize,
                  height: btnSize,
                  child: Center(
                    child: TopBarGlobeIcon(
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
    );
  }
}

class _LanguageSheet extends StatelessWidget {
  const _LanguageSheet();

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final isDesktop = Responsive.isDesktop(context);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, isDesktop ? 20 : 8, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isDesktop) ...[
              // Drag handle — the standard modern bottom-sheet affordance.
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.warmDark.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
            ],
            Row(
              children: [
                Expanded(
                  child: Text(
                    lang.t('settings_language'),
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.warmDark,
                    ),
                  ),
                ),
                if (isDesktop)
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20),
                    color: AppColors.muted,
                    onPressed: () => Navigator.pop(context),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            _LangOption(
              flag: 'PH',
              label: 'Tagalog',
              selected: lang.isTagalog,
              onTap: () {
                lang.setLanguage(AppLanguage.tagalog);
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 10),
            _LangOption(
              flag: 'BC',
              label: 'Bicol',
              selected: lang.isBicol,
              onTap: () {
                lang.setLanguage(AppLanguage.bicol);
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 10),
            _LangOption(
              flag: 'UK',
              label: 'English',
              selected: lang.isEnglish,
              onTap: () {
                lang.setLanguage(AppLanguage.english);
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _LangOption extends StatelessWidget {
  final String flag;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _LangOption({
    required this.flag,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isPlainCode = DisplayUtils.isPlainText(flag);

    return HoverBuilder(
      builder: (context, hovered) => PressableScale(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          mouseCursor: SystemMouseCursors.click,
          child: AnimatedContainer(
            duration: AppMotion.fast,
            curve: AppMotion.easeOut,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.sage.withValues(alpha: 0.12)
                  : (hovered ? AppColors.fieldFill : AppColors.paper),
              borderRadius: BorderRadius.circular(12),
              border: selected
                  ? Border.all(color: AppColors.sage, width: 1)
                  : null,
              boxShadow: selected
                  ? null
                  : [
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
            child: Row(
              children: [
                Text(
                  flag,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: isPlainCode ? 15 : 24,
                    letterSpacing: isPlainCode ? 0.5 : 0,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 15,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    color: AppColors.warmDark,
                  ),
                ),
                const Spacer(),
                if (selected)
                  const Icon(
                    Icons.check_circle,
                    color: AppColors.sage,
                    size: 20,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
