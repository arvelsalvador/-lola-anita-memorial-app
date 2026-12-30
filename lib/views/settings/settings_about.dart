part of 'settings_page.dart';

/// About Us: brand card, "why we made this", rows into the Story /
/// Gallery / Words tabs, a made-with-love card, and a thank-you.
class _AboutUsPage extends StatelessWidget {
  /// Opens a Home tab (provided by Home). Rows land on real tabs.
  final ValueChanged<int>? onOpenTab;

  const _AboutUsPage({this.onOpenTab});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    return _DetailScaffold(
      title: lang.t('settings_about_app_title'),
      builder: (_, entrance) => _AboutUsContent(
        onOpenTab: onOpenTab,
        entrance: entrance,
      ),
    );
  }
}

class _AboutUsContent extends StatelessWidget {
  final ValueChanged<int>? onOpenTab;
  final Animation<double>? entrance;

  const _AboutUsContent({this.onOpenTab, this.entrance});

  void _goTab(BuildContext context, int index) {
    Navigator.of(context).popUntil((route) => route.isFirst);
    onOpenTab?.call(index);
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PageEntranceBeat(
          animation: entrance,
          begin: 0.06,
          end: 0.64,
          offsetY: 24,
          beginScale: 0.96,
          child: Container(
            width: double.infinity,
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
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  button: true,
                  label: lang.t('nav_home') == 'Home'
                      ? 'Go to Home'
                      : (lang.t('nav_home') == 'Harong'
                            ? 'Magduman sa Harong'
                            : 'Pumunta sa Tahanan'),
                  child: Tooltip(
                    message: lang.t('nav_home') == 'Home'
                        ? 'Go to Home'
                        : (lang.t('nav_home') == 'Harong'
                              ? 'Magduman sa Harong'
                              : 'Pumunta sa Tahanan'),
                    child: Material(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        mouseCursor: SystemMouseCursors.click,
                        onTap: () => _goTab(context, 0),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 2,
                            vertical: 4,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: AppColors.sage.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                child: const Icon(
                                  Icons.eco_rounded,
                                  size: 18,
                                  color: AppColors.sage,
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Text(
                                'Nanay Anita',
                                style: TextStyle(
                                  fontFamily: 'PlayfairDisplay',
                                  fontFamilyFallback: [
                                    'Times New Roman',
                                    'serif',
                                  ],
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.warmDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  lang.t('settings_about_app_body'),
                  style: AppTextStyles.bodyText.copyWith(
                    color: AppColors.warmDark,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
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
                  child: Text(
                    lang.t('settings_about_app_version'),
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: AppColors.warmDark,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  lang.t('settings_about_app_credits'),
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    color: AppColors.warmDark,
                    height: 1.55,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 26),
        PageEntranceBeat(
          animation: entrance,
          begin: 0.18,
          end: 0.76,
          offsetY: 18,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                lang.t('settings_about_why_title'),
                style: const TextStyle(
                  fontFamily: 'PlayfairDisplay',
                  fontFamilyFallback: ['Times New Roman', 'serif'],
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.warmDark,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: 32,
                height: 2.5,
                decoration: BoxDecoration(
                  color: AppColors.sage.withValues(alpha: 0.75),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                lang.t('settings_about_why_body'),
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
          begin: 0.28,
          end: 0.86,
          offsetY: 18,
          beginScale: 0.98,
          child: Container(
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
                _AboutRow(
                  icon: Icons.menu_book_outlined,
                  title: lang.t('settings_about_memories_title'),
                  body: lang.t('settings_about_memories_body'),
                  onTap: () => _goTab(context, 0),
                ),
                const Divider(
                  height: 1,
                  thickness: 1,
                  indent: 72,
                  endIndent: 16,
                  color: AppColors.border,
                ),
                _AboutRow(
                  icon: Icons.image_outlined,
                  title: lang.t('settings_about_photos_title'),
                  body: lang.t('settings_about_photos_body'),
                  onTap: () => _goTab(context, 1),
                ),
                const Divider(
                  height: 1,
                  thickness: 1,
                  indent: 72,
                  endIndent: 16,
                  color: AppColors.border,
                ),
                _AboutRow(
                  icon: Icons.chat_bubble_outline_rounded,
                  title: lang.t('settings_about_messages_title'),
                  body: lang.t('settings_about_messages_body'),
                  onTap: () => _goTab(context, 3),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        PageEntranceBeat(
          animation: entrance,
          begin: 0.36,
          end: 0.94,
          offsetY: 16,
          child: Container(
            decoration: BoxDecoration(
              color: Color.alphaBlend(
                AppColors.sage.withValues(alpha: 0.09),
                AppColors.paper,
              ),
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
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.paper,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.warmDark.withValues(alpha: 0.08),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.favorite_rounded,
                    size: 19,
                    color: AppColors.sage,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lang.t('settings_about_made_title'),
                        style: const TextStyle(
                          fontFamily: 'PlayfairDisplay',
                          fontFamilyFallback: ['Times New Roman', 'serif'],
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.warmDark,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        lang.t('settings_about_made_body'),
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12.5,
                          color: AppColors.warmDark,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        PageEntranceBeat(
          animation: entrance,
          begin: 0.44,
          end: 1.0,
          offsetY: 12,
          child: Center(
            child: Text(
              lang.t('settings_about_thanks'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'PlayfairDisplay',
                fontFamilyFallback: ['Times New Roman', 'serif'],
                fontStyle: FontStyle.italic,
                fontSize: 13.5,
                color: AppColors.muted,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// One tappable row inside the About-Us card: tinted sage icon badge,
/// title + blurb, trailing chevron.
class _AboutRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final VoidCallback onTap;

  const _AboutRow({
    required this.icon,
    required this.title,
    required this.body,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        mouseCursor: SystemMouseCursors.click,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.sage.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, size: 20, color: AppColors.sage),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.warmDark,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      body,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12.5,
                        color: AppColors.warmDark,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                size: 22,
                color: AppColors.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

