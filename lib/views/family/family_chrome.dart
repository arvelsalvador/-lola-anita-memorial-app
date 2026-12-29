part of 'family_page.dart';

// -- Summary --
/// A "view all" row for a group that isn't expanded into individual member
/// cards (e.g. "Mga Apo", "Mga Pamangkin"): thumbnail, localized label,
/// member count, and a chevron.
class FamilySummaryCard extends StatelessWidget {
  final String viewAllLabelKey;
  final int count;
  final VoidCallback? onTap;

  const FamilySummaryCard({
    super.key,
    required this.viewAllLabelKey,
    required this.count,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();

    return PressableScale(
      enabled: onTap != null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: OrnamentalCard(
        radius: 16,
        borderColor: AppColors.cardOutline,
        borderAlpha: 1.0,
        borderWidth: 1.4,
        shadowOpacity: 0.04,
        shadowBlur: 8,
        shadowOffset: const Offset(0, 3),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            const GradientAvatar(
              size: 40,
              icon: Icons.people_alt_rounded,
              iconSize: 20,
              iconColor: AppColors.roseDeep,
              gradientEndAlpha: 0.6,
              borderAlpha: 0.2,
              borderWidth: 0.6,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lang.t(viewAllLabelKey),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.homeContent.copyWith(
                      fontSize: 12.5,
                      color: AppColors.roseDeep,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$count ${_familyText(lang, 'family_members_word', 'miyembro')}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.homeContent.copyWith(
                      fontSize: 10.5,
                      color: AppColors.warmDark,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: AppColors.rose.withValues(alpha: 0.7),
            ),
          ],
        ),
      ),
      ),
    );
  }
}

