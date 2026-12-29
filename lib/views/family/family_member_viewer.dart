part of 'family_page.dart';

/// Opens the member's display picture full-screen with pinch-to-zoom.
/// Pushed above the member detail sheet, so closing it returns to the
/// sheet. No-op when the member has no photo.
void showMemberPhotoViewer(BuildContext context, FamilyMember member) {
  if (member.photoPath == null) return;
  Navigator.of(context).push(
    overlayRoute(
      _MemberPhotoViewer(member: member),
      barrierColor: AppColors.viewerBackground.withValues(alpha: 0.94),
      barrierDismissible: true,
    ),
  );
}

/// Full-screen viewer for one member's display picture: pinch-to-zoom
/// via [InteractiveViewer], member name caption, close button. A quick
/// tap anywhere dismisses; an active drag/pinch gesture wins over the
/// tap recognizer so zooming and panning still work.
class _MemberPhotoViewer extends StatelessWidget {
  final FamilyMember member;

  const _MemberPhotoViewer({required this.member});

  @override
  Widget build(BuildContext context) {
    final photoPath = member.photoPath;
    if (photoPath == null) return const SizedBox.shrink();
    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context).pop(),
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Stack(
              fit: StackFit.expand,
              children: [
                InteractiveViewer(
                  minScale: 0.8,
                  maxScale: 4.0,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.of(context).pop(),
                    // Tight bounds so BoxFit.contain scales small sources
                    // (e.g. low-res portraits) UP to fill the screen instead
                    // of rendering them at intrinsic pixel size.
                    child: SizedBox.expand(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Image.asset(
                          photoPath,
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.high,
                          // Full-screen viewer: bounded to the longest screen
                          // edge (covers both orientations) instead of native
                          // camera resolution.
                          cacheWidth: ImageDecode.width(
                            MediaQuery.sizeOf(context).longestSide,
                            context,
                          ),
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(
                                Icons.broken_image,
                                size: 80,
                                color: AppColors.muted,
                              ),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: IconButton(
                    // App-locale close label (not the system locale) so the
                    // tooltip follows the in-app EN/TL/BC toggle.
                    tooltip: context.read<LanguageProvider>().t(
                      'family_sheet_close',
                    ),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.linen,
                      size: 28,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                Positioned(
                  left: 24,
                  right: 24,
                  bottom: 24,
                  child: Text(
                    member.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.linen,
                    ),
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

/// Opens the shared member-detail bottom sheet for [member]. This is THE
/// popup for every relative card — Mga Anak, Mga Kapatid, Mga Apo and any
/// future section all funnel through here; only the tapped person's data
/// differs. Dismisses via swipe-down, tapping the barrier, or the X button.
void showMemberDetailSheet(BuildContext context, FamilyMember member) {
  final hasDetails =
      member.storyKey != null ||
      member.bioKey != null ||
      member.birthplace != null ||
      member.occupation != null ||
      member.activeSince != null ||
      member.nickname != null ||
      member.spouseName != null ||
      member.childrenCount != null ||
      member.grandchildrenCount != null ||
      (member.quoteKey)?.isNotEmpty == true;
  Responsive.showAdaptiveModal<void>(
    context: context,
    desktopMaxWidth: hasDetails ? 680 : 460,
    backgroundColor: AppColors.cream,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _MemberDetailSheet(member: member),
  );
}

/// Editorial member-detail bottom sheet: double-ringed circular portrait,
/// serif name, muted role subtitle, and soft ivory rounded cards for
/// Buong Kuwento, Pagkakakilanlan, and Pamilya, plus a bottom outlined
/// "Tingnan sa puno ng pamilya" button.
class _MemberDetailSheet extends StatelessWidget {
  final FamilyMember member;

  const _MemberDetailSheet({required this.member});

  static const Color _cardFill = AppColors.paper;
  static const Color _dividerColor = AppColors.border;
  static const Color _mutedInk = AppColors.muted;
  static const Color _accentSienna = AppColors.sienna;

  Widget _sectionHeading(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 16.5,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        height: 1.2,
        color: AppColors.warmDark,
      ),
    );
  }

  Widget _infoCard({required Widget child, EdgeInsets? padding}) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: _cardFill,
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
      child: child,
    );
  }

  Widget _buildRowsCard(List<({String label, String value})> rows) {
    return _infoCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0)
              const Divider(
                height: 1,
                thickness: 0.8,
                indent: 16,
                endIndent: 16,
                color: _dividerColor,
              ),
            _SheetRow(label: rows[i].label, value: rows[i].value),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final isDesktop = Responsive.isDesktop(context);

    String? ageText;
    if (member.yearsLabel != null) {
      ageText = member.yearsLabel;
    } else if (member.ageYears != null) {
      ageText = lang.t('family_age_years', {'count': '${member.ageYears}'});
    } else if (member.ageMonths != null) {
      ageText = lang.t('family_age_months', {'count': '${member.ageMonths}'});
    }

    final identityRows = <({String label, String value})>[
      if (member.birthplace != null)
        (label: lang.t('family_sheet_birthplace'), value: member.birthplace!),
      if (member.occupation != null)
        (label: lang.t('family_sheet_occupation'), value: member.occupation!),
      if (member.activeSince != null)
        (label: lang.t('family_sheet_active_since'), value: member.activeSince!),
      if (member.nickname != null)
        (label: lang.t('family_sheet_nickname'), value: member.nickname!),
    ];

    final familyRows = <({String label, String value})>[
      if (member.spouseName != null ||
          member.childrenCount != null ||
          member.grandchildrenCount != null)
        (
          label: lang.t('family_sheet_spouse'),
          value: member.spouseName ?? lang.t('family_sheet_not_recorded'),
        ),
      if (member.childrenCount != null)
        (
          label: lang.t('family_sheet_children'),
          value: lang.t('family_sheet_children_count', {
            'count': '${member.childrenCount}',
          }),
        ),
      if (member.grandchildrenCount != null)
        (
          label: lang.t('family_sheet_grandchildren'),
          value: lang.t('family_sheet_grandchildren_count', {
            'count': '${member.grandchildrenCount}',
          }),
        ),
    ];

    final hasDetails =
        member.storyKey != null ||
        member.bioKey != null ||
        identityRows.isNotEmpty ||
        familyRows.isNotEmpty ||
        (member.quoteKey)?.isNotEmpty == true;

    final roleText = lang.t(member.roleKey);
    final viewTreeLabel = lang.isEnglish
        ? 'View in family tree'
        : (lang.isBicol
              ? 'Hilingon sa puon kan pamilya'
              : 'Tingnan sa puno ng pamilya');

    final portraitWidget = Container(
      width: 118,
      height: 118,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.warmBorder, width: 1.5),
      ),
      child: Container(
        padding: const EdgeInsets.all(2.5),
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: _cardFill,
        ),
        child: ClipOval(
          child: member.photoPath != null
              ? Image.asset(
                  member.photoPath!,
                  fit: BoxFit.cover,
                  cacheWidth: ImageDecode.width(118, context),
                  gaplessPlayback: true,
                  filterQuality: FilterQuality.medium,
                  errorBuilder: (_, _, _) => _MemberPortrait(
                    member: member,
                    size: 108,
                    ringWidth: 0,
                    initialsFontSize: 32,
                  ),
                )
              : _MemberPortrait(
                  member: member,
                  size: 108,
                  ringWidth: 0,
                  initialsFontSize: 32,
                ),
        ),
      ),
    );

    final profileSummary = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Center(
          child: member.photoPath == null
              ? portraitWidget
              : Semantics(
                  button: true,
                  image: true,
                  label: _familyText(
                    lang,
                    'family_sheet_view_photo',
                    'View full photo',
                  ),
                  child: Tooltip(
                    message: _familyText(
                      lang,
                      'family_sheet_view_photo',
                      'View full photo',
                    ),
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: () => showMemberPhotoViewer(context, member),
                        child: portraitWidget,
                      ),
                    ),
                  ),
                ),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            member.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 25,
              height: 1.15,
              letterSpacing: -0.4,
              fontWeight: FontWeight.w700,
              color: AppColors.warmDark,
            ),
          ),
        ),
        if (roleText.isNotEmpty) ...[
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              roleText,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 13.5,
                fontWeight: FontWeight.w400,
                color: _mutedInk,
              ),
            ),
          ),
        ],
        if (ageText != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: _cardFill,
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
              ageText,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: _mutedInk,
              ),
            ),
          ),
        ],
      ],
    );

    final hPad = isDesktop ? 4.0 : 20.0;
    final detailsList = Padding(
      padding: EdgeInsets.symmetric(horizontal: hPad),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (member.storyKey != null || member.bioKey != null) ...[
            if (!isDesktop) const SizedBox(height: 20),
            _sectionHeading(lang.t('family_sheet_full_story')),
            const SizedBox(height: 8),
            _infoCard(
              padding: const EdgeInsets.all(16),
              child: Text(
                member.storyKey != null
                    ? lang.t(member.storyKey!)
                    : lang.t(member.bioKey!),
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  height: 1.6,
                  color: AppColors.warmDark,
                ),
              ),
            ),
          ],
          if (identityRows.isNotEmpty) ...[
            const SizedBox(height: 18),
            _sectionHeading(lang.t('family_sheet_identity')),
            const SizedBox(height: 8),
            _buildRowsCard(identityRows),
          ],
          if (familyRows.isNotEmpty) ...[
            const SizedBox(height: 18),
            _sectionHeading(lang.t('family_sheet_family')),
            const SizedBox(height: 8),
            _buildRowsCard(familyRows),
          ],
          if ((member.quoteKey)?.isNotEmpty == true) ...[
            const SizedBox(height: 16),
            _infoCard(
              padding: const EdgeInsets.all(16),
              child: Text(
                '"${lang.t(member.quoteKey!)}"',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13.5,
                  height: 1.55,
                  color: AppColors.warmDark,
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          Container(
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
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                backgroundColor: _cardFill,
                foregroundColor: _accentSienna,
                elevation: 0,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                viewTreeLabel,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _accentSienna,
                ),
              ),
            ),
          ),
        ],
      ),
    );

    final closeButton = Tooltip(
      message: lang.t('family_sheet_close'),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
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
          color: AppColors.paper,
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            mouseCursor: SystemMouseCursors.click,
            onTap: () => Navigator.of(context).pop(),
            child: const SizedBox(
              width: 36,
              height: 36,
              child: Icon(
                Icons.close_rounded,
                size: 19,
                color: AppColors.warmDark,
              ),
            ),
          ),
        ),
      ),
    );

    if (isDesktop && hasDetails) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 14, 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [closeButton],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 0, 28, 28),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 230, child: profileSummary),
                  Container(
                    width: 1,
                    height: 220,
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    color: _dividerColor,
                  ),
                  Expanded(child: detailsList),
                ],
              ),
            ),
          ),
        ],
      );
    }

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).padding.bottom + (isDesktop ? 28 : 22),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 52,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (!isDesktop)
                    Positioned(
                      top: 10,
                      child: Container(
                        width: 38,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.stoneBorder,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  Positioned(
                    right: 16,
                    top: 14,
                    child: closeButton,
                  ),
                ],
              ),
            ),
            profileSummary,
            detailsList,
          ],
        ),
      ),
    );
  }
}

/// One label/value row inside a grouped info card in the member detail sheet.
class _SheetRow extends StatelessWidget {
  final String label;
  final String value;

  const _SheetRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppColors.warmDark,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 13.5,
                fontWeight: FontWeight.w400,
                color: AppColors.warmDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

