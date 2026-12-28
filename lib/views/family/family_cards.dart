part of 'family_page.dart';

/// Whether a group should be rendered with the grandchildren layout
/// (circular avatars + age labels).
bool _isApoGroup(FamilyGroup group) =>
    group.members.isNotEmpty &&
    group.members.any((m) => m.ageYears != null || m.ageMonths != null);

/// Whether a group renders the straight per-column descent design (the
/// "Mga Apo" look): vertically via FamilyApoSection (the pager) when the
/// data has ages (see [_isApoGroup]); otherwise the generic grid draws
/// its own straight lines through the header. FamilyPage also uses this
/// to skip the generic single-spine connector right before the section,
/// since the section draws its own per-column continuation.
bool _isStraightDescentGroup(FamilyGroup group) =>
    group.labelKey == 'family_group_grandchildren';

// -- Portraits --
/// Compact version of the root-member plaque for one member inside a
/// group: framed circular portrait (or initials placeholder), centered
/// name, italic role, and any tags — same design language as
/// FamilyRootCard.
class _MemberThumbnailCard extends StatelessWidget {
  final FamilyMember member;

  /// Portrait diameter override for tight grids (e.g. four grandchildren
  /// across a phone); null keeps the default 88px portrait.
  final double? portraitSize;

  const _MemberThumbnailCard({required this.member, this.portraitSize});

  @override
  Widget build(BuildContext context) {
    // Whole card is the tap target (photo or name) — opens the
    // shared detail sheet for this person. HoverBuilder adds desktop
    // click cursor and a soft gold edge lift without changing mobile visuals.
    return HoverBuilder(
      builder: (context, hovered) => PressableScale(
        child: GestureDetector(
          onTap: () => showMemberDetailSheet(context, member),
          child: OrnamentalCard(
            width: double.infinity,
            radius: 12,
            borderColor: hovered ? AppColors.gold : AppColors.muted,
            borderAlpha: hovered ? 0.55 : 0.16,
            borderWidth: hovered ? 1.1 : 0.8,
            shadowOpacity: hovered ? 0.09 : 0.03,
            shadowBlur: hovered ? 14 : 10,
            shadowOffset: Offset(0, hovered ? 4 : 2),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _MemberPortrait(member: member, size: portraitSize ?? 88),
                const SizedBox(height: 9),
                Text(
                  member.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w700,
                    fontSize: 11.5,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The framed circular portrait used across the family page: gold ring,
/// white gap, clipped photo — or the initials placeholder when the member
/// has no photo yet. Sizing/ring/badge are parameterized so the root card
/// can reuse this with bolder styling instead of duplicating it.
class _MemberPortrait extends StatelessWidget {
  final FamilyMember member;
  final double size;
  final double ringAlpha;
  final double ringWidth;
  final double badgeSize;
  final double badgeIconSize;
  final double badgeBorderWidth;
  final Offset badgeOffset;
  final double initialsFontSize;

  const _MemberPortrait({
    required this.member,
    this.size = 88,
    this.ringAlpha = 0.4,
    this.ringWidth = 1.3,
    this.badgeSize = 18,
    this.badgeIconSize = 9,
    this.badgeBorderWidth = 1.5,
    this.badgeOffset = const Offset(-1, -1),
    this.initialsFontSize = 22,
  });

  @override
  Widget build(BuildContext context) {
    final initials = DisplayUtils.initialsOf(member.name);

    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.paper,
        border: Border.all(
          color: AppColors.gold.withValues(alpha: ringAlpha),
          width: ringWidth,
        ),
      ),
      child: ClipOval(
        child: member.photoPath == null
            ? _InitialsTile(initials: initials, fontSize: initialsFontSize)
            : Image.asset(
                member.photoPath!,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.high,
                cacheWidth: ImageDecode.width(size, context),
                errorBuilder: (context, error, stackTrace) => _InitialsTile(
                  initials: initials,
                  fontSize: initialsFontSize,
                ),
              ),
      ),
    );
  }
}

class _InitialsTile extends StatelessWidget {
  final String initials;
  final double fontSize;

  const _InitialsTile({required this.initials, this.fontSize = 22});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.blushPaper,
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          color: AppColors.roseDeep,
        ),
      ),
    );
  }
}

