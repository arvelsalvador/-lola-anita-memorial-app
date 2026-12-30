part of 'settings_page.dart';

/// About the Developer: portfolio card — sprig-dressed header with the
/// profile photo, name, role between rules, dedication, icon chips,
/// a full-width button into the Family page, and two mini cards
/// (Projects, For Nanay) below.
class _AboutDeveloperPage extends StatelessWidget {
  const _AboutDeveloperPage({this.onViewFamily});

  /// Opens the Family tab in the bottom nav (provided by Home).
  final VoidCallback? onViewFamily;

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    return _DetailScaffold(
      title: lang.t('settings_about_dev_title'),
      builder: (_, entrance) => _AboutDeveloperContent(
        onViewFamily: onViewFamily,
        entrance: entrance,
      ),
    );
  }
}

class _AboutDeveloperContent extends StatelessWidget {
  const _AboutDeveloperContent({this.onViewFamily, this.entrance});

  final VoidCallback? onViewFamily;
  final Animation<double>? entrance;

  static const _photo = 'assets/images/family_dp/arvel.jpg';

  /// Closes Settings entirely, then jumps to the real Family tab —
  /// not a separate page.
  void _openFamily(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
    onViewFamily?.call();
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: AppColors.paper,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.warmDark.withValues(alpha: 0.08),
                blurRadius: 20,
                spreadRadius: -2,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: AppColors.warmDark.withValues(alpha: 0.04),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              // Soft botanical sage wash behind the developer portrait.
              PageEntranceBeat(
                animation: entrance,
                begin: 0.06,
                end: 0.66,
                offsetY: 24,
                beginScale: 0.94,
                child: Container(
                  height: 152,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColors.sage.withValues(alpha: 0.14),
                        AppColors.sage.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                  child: Center(
                    child: Container(
                      width: 108,
                      height: 108,
                      padding: const EdgeInsets.all(3.5),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.parchment,
                        border: Border.all(
                          color: AppColors.warmBorder.withValues(alpha: 0.75),
                          width: 1.1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.warmDark.withValues(alpha: 0.12),
                            blurRadius: 14,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.sage.withValues(alpha: 0.65),
                            width: 1.4,
                          ),
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            _photo,
                            fit: BoxFit.cover,
                            filterQuality: FilterQuality.high,
                            cacheWidth: ImageDecode.width(108, context),
                            errorBuilder: (_, _, _) => Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.sage.withValues(alpha: 0.14),
                              ),
                              child: const Text(
                                'AS',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 28,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.sage,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 4, 22, 22),
                child: Column(
                  children: [
                    PageEntranceBeat(
                      animation: entrance,
                      begin: 0.18,
                      end: 0.76,
                      offsetY: 18,
                      child: Column(
                        children: [
                          const Text(
                            'Arvel Salvador',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'PlayfairDisplay',
                              fontFamilyFallback: ['Times New Roman', 'serif'],
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: AppColors.warmDark,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Expanded(
                                child: Divider(
                                  color: AppColors.border,
                                  thickness: 1,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                lang.t('settings_about_dev_role'),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.3,
                                  color: AppColors.sage,
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Divider(
                                  color: AppColors.border,
                                  thickness: 1,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Text(
                            lang.t('settings_about_dev_dedication'),
                            textAlign: TextAlign.justify,
                            style: AppTextStyles.bodyText.copyWith(
                              color: AppColors.warmDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    PageEntranceBeat(
                      animation: entrance,
                      begin: 0.30,
                      end: 0.88,
                      offsetY: 16,
                      child: Column(
                        children: [
                          Row(
                            children: [
                              const Expanded(
                                child: Divider(
                                  color: AppColors.border,
                                  thickness: 1,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                lang
                                    .t('settings_about_dev_built_with')
                                    .toUpperCase(),
                                style: AppTextStyles.sectionLabel.copyWith(
                                  color: AppColors.sage,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Divider(
                                  color: AppColors.border,
                                  thickness: 1,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          _StackGroup(
                            label: lang.t('settings_stack_languages'),
                            children: const [
                              _TechChip(icon: Icons.web_rounded, label: 'HTML'),
                              _TechChip(
                                icon: Icons.palette_outlined,
                                label: 'CSS',
                              ),
                              _TechChip(
                                icon: Icons.javascript_rounded,
                                label: 'JavaScript',
                              ),
                              _TechChip(icon: Icons.dns_outlined, label: 'PHP'),
                              _TechChip(
                                icon: Icons.terminal_rounded,
                                label: 'Python',
                              ),
                              _TechChip(
                                icon: Icons.window_outlined,
                                label: 'VB.NET',
                              ),
                              _TechChip(
                                icon: Icons.code_rounded,
                                label: 'Dart',
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          _StackGroup(
                            label: lang.t('settings_stack_frameworks'),
                            children: const [
                              _TechChip(
                                icon: Icons.hub_outlined,
                                label: 'React',
                              ),
                              _TechChip(
                                icon: Icons.flutter_dash,
                                label: 'Flutter',
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          _StackGroup(
                            label: lang.t('settings_stack_tools'),
                            children: const [
                              _TechChip(
                                icon: Icons.local_fire_department_rounded,
                                label: 'Firebase',
                              ),
                              _TechChip(
                                icon: Icons.source_outlined,
                                label: 'GitHub',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    PageEntranceBeat(
                      animation: entrance,
                      begin: 0.42,
                      end: 1.0,
                      offsetY: 14,
                      child: _FamilyButton(
                        label: lang.t('settings_about_dev_view_family'),
                        onTap: () => _openFamily(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// One labeled stack group (languages, frameworks, tools): a small
/// section label over a left-aligned chip flow, so the stack reads as
/// tidy rows instead of one ragged cloud.
class _StackGroup extends StatelessWidget {
  final String label;
  final List<Widget> children;
  const _StackGroup({required this.label, required this.children});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.sectionLabel.copyWith(
              color: AppColors.warmDark,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.6,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: children),
        ],
      ),
    );
  }
}

/// Pill chip with a small icon, used for the developer's stack.
/// Labels name only stack this memorial verifiably uses (pubspec).
class _TechChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _TechChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.warmDark.withValues(alpha: 0.08),
            blurRadius: 12,
            spreadRadius: -2,
            offset: const Offset(0, 5),
          ),
          BoxShadow(
            color: AppColors.warmDark.withValues(alpha: 0.04),
            blurRadius: 4,
            offset: const Offset(0, 1.5),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.sage),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.warmDark,
            ),
          ),
        ],
      ),
    );
  }
}

/// Full-width sage-green stadium pill button opening the Family page.
class _FamilyButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _FamilyButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.warmDark.withValues(alpha: 0.08),
            blurRadius: 20,
            spreadRadius: -2,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: AppColors.warmDark.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.sage,
          foregroundColor: AppColors.linen,
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.people_outline_rounded,
              size: 20,
              color: AppColors.linen,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.linen,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.arrow_forward_rounded,
              size: 19,
              color: AppColors.linen,
            ),
          ],
        ),
      ),
    );
  }
}



