part of 'family_page.dart';

/// Slim pill-shaped search field over the whole pamilyang Lumbao — the
/// "Lahat / Direktang pamilya / Mga Apo" filter pills keep scrolling the
/// page, while this field live-filters members by name (and spouse name)
/// across every group, root included. Results render as tappable tiles
/// that open the same detail sheet as the member cards.
class FamilySearchBar extends StatefulWidget {
  const FamilySearchBar({super.key});

  @override
  State<FamilySearchBar> createState() => _FamilySearchBarState();
}

class _FamilySearchBarState extends State<FamilySearchBar> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();
  Timer? _debounce;
  String _query = '';

  /// Cached flat roster of every searchable person (root + groups + spouses).
  late final List<FamilyMember> _people = _buildAllPeople(FamilyController.data);

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    if (value.isEmpty) {
      if (_query.isNotEmpty) setState(() => _query = '');
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 150), () {
      if (!mounted || _query == value) return;
      setState(() => _query = value);
    });
  }

  /// Every person reachable from the family data: each group's members,
  /// plus spouses (shown as "+ Name" on tree cards) and the root.
  List<FamilyMember> _buildAllPeople(FamilyModel data) {
    final people = <FamilyMember>[data.rootMember];
    final seen = <String>{data.rootMember.name};
    for (final group in data.groups) {
      for (final member in group.members) {
        if (seen.add(member.name)) people.add(member);
      }
      for (final member in group.members) {
        final spouse = member.spouseName;
        if (spouse != null && seen.add(spouse)) {
          people.add(
            FamilyMember(
              name: spouse,
              // Synthetic in-law: do NOT inherit the partner's roleKey
              // (it would label e.g. an asawa as "Anak" in the detail
              // sheet). 'family_sheet_spouse' already exists in all
              // three languages as the gender-neutral "Spouse" label.
              roleKey: 'family_sheet_spouse',
              spouseOf: member.name,
            ),
          );
        }
      }
    }
    return people;
  }

  List<FamilyMember> _matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    return _people
        .where(
          (m) =>
              m.name.toLowerCase().contains(q) ||
              (m.spouseOf ?? '').toLowerCase().contains(q),
        )
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final results = _matches(_query);

    return Column(
      children: [
        Container(
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.paper,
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
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              const Icon(
                Icons.search_rounded,
                size: 21,
                color: AppColors.muted,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _controller,
                  focusNode: _focus,
                  onChanged: _onSearchChanged,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14.5,
                    color: AppColors.warmDark,
                  ),
                  decoration: InputDecoration.collapsed(
                    hintText: lang.t('family_search_hint'),
                    hintStyle: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14.5,
                      color: AppColors.warmDark,
                    ),
                  ),
                ),
              ),
              if (_controller.text.isNotEmpty || _query.isNotEmpty) ...[
                const SizedBox(width: 8),
                InkWell(
                  onTap: () {
                    _debounce?.cancel();
                    _controller.clear();
                    _focus.unfocus();
                    setState(() => _query = '');
                  },
                  customBorder: const CircleBorder(),
                  child: const Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ],
          ),
        ),
        // Results panel — appears under the field while a query is active.
        if (_query.trim().isNotEmpty) ...[
          const SizedBox(height: 8),
          OrnamentalCard(
            radius: 16,
            borderColor: AppColors.cardOutline,
            borderAlpha: 1.0,
            borderWidth: 1.4,
            shadowOpacity: 0.03,
            shadowBlur: 10,
            shadowOffset: const Offset(0, 3),
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: results.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    child: Center(
                      child: Text(
                        lang.t('family_search_empty'),
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          color: AppColors.warmDark,
                        ),
                      ),
                    ),
                  )
                : ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 220),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            lang.t('family_search_results', {
                              'count': '${results.length}',
                            }),
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 11,
                              letterSpacing: 0.6,
                              color: AppColors.warmDark,
                            ),
                          ),
                        ),
                      ),
                      for (final member in results)
                        _SearchResultTile(member: member),
                    ],
                  ),
                ),
              ),
          ),
        ],
      ],
    );
  }
}

/// One row in the family search results: avatar, name, and the localized
/// relation label. Tapping opens the shared member detail sheet.
class _SearchResultTile extends StatelessWidget {
  final FamilyMember member;

  const _SearchResultTile({required this.member});

  @override
  Widget build(BuildContext context) {
    final initials = DisplayUtils.initialsOf(member.name);
    final colorIndex = member.name.hashCode.abs();
    final bg = _apoAvatarBg[colorIndex % _apoAvatarBg.length];
    final fg = _apoAvatarText[colorIndex % _apoAvatarText.length];

    return InkWell(
      onTap: () => showMemberDetailSheet(context, member),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: member.photoPath == null ? bg : AppColors.paper,
              ),
              child: member.photoPath == null
                  ? Center(
                      child: Text(
                        initials,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: fg,
                        ),
                      ),
                    )
                  : ClipOval(
                      child: Image.asset(
                        member.photoPath!,
                        fit: BoxFit.cover,
                        filterQuality: FilterQuality.high,
                        cacheWidth: ImageDecode.width(38, context),
                        errorBuilder: (_, _, _) => Center(
                          child: Text(
                            initials,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: fg,
                            ),
                          ),
                        ),
                      ),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                member.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.warmDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

