part of 'family_page.dart';

/// The framed circular portrait used across the family detail sheet: gold ring,
/// white gap, clipped photo — or the initials placeholder when the member
/// has no photo yet.
class _MemberPortrait extends StatelessWidget {
  final FamilyMember member;
  final double size;
  final double ringWidth;
  final double initialsFontSize;

  const _MemberPortrait({
    required this.member,
    this.size = 88,
    this.ringWidth = 1.3,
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
          color: AppColors.gold.withValues(alpha: 0.4),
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

