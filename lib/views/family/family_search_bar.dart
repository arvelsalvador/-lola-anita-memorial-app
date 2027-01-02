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
  static const int _pageSize = 15;

  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();
  Timer? _debounce;
  String _query = '';
  int _visibleCount = _pageSize;

  /// Cached flat roster of every searchable person (root + groups + spouses).
  late final List<FamilyMember> _people = _buildAllPeople(
    FamilyController.data,
  );

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _focus.removeListener(_onFocusChanged);
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    if (value.isEmpty) {
      if (_query.isNotEmpty || _visibleCount != _pageSize) {
        setState(() {
          _query = '';
          _visibleCount = _pageSize;
        });
      }
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 150), () {
      if (!mounted || _query == value) return;
      setState(() {
        _query = value;
        _visibleCount = _pageSize;
      });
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
    final focused = _focus.hasFocus;

    return Column(
      children: [
        AnimatedContainer(
          duration: AppMotion.fast,
          curve: AppMotion.easeOut,
          height: 50,
          decoration: AppDecorations.searchField(focused: focused),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              Icon(
                Icons.search_rounded,
                size: 21,
                color: focused ? AppColors.sage : AppColors.muted,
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
                  decoration: InputDecoration(
                    hintText: lang.t('family_search_hint'),
                    hintStyle: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14.5,
                      color: AppColors.muted,
                    ),
                    filled: false,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedErrorBorder: InputBorder.none,
                  ),
                ),
              ),
              if (_controller.text.isNotEmpty || _query.isNotEmpty) ...[
                const SizedBox(width: 8),
                IconButton(
                  constraints: const BoxConstraints.tightFor(
                    width: 44,
                    height: 44,
                  ),
                  padding: EdgeInsets.zero,
                  splashRadius: 22,
                  onPressed: () {
                    _debounce?.cancel();
                    _controller.clear();
                    _focus.unfocus();
                    setState(() {
                      _query = '';
                      _visibleCount = _pageSize;
                    });
                  },
                  icon: const Icon(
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
            borderColor: AppColors.warmBorder,
            borderAlpha: 0.34,
            borderWidth: 0.8,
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
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.6,
                                color: AppColors.warmMid,
                              ),
                            ),
                          ),
                        ),
                        Flexible(
                          child: NotificationListener<ScrollUpdateNotification>(
                            onNotification: (notification) {
                              if (notification.metrics.extentAfter < 160 &&
                                  _visibleCount < results.length) {
                                setState(() {
                                  _visibleCount = math.min(
                                    _visibleCount + _pageSize,
                                    results.length,
                                  );
                                });
                              }
                              return false;
                            },
                            child: ListView.builder(
                              shrinkWrap: true,
                              itemCount: math.min(
                                _visibleCount,
                                results.length,
                              ),
                              itemBuilder: (context, index) =>
                                  _SearchResultTile(member: results[index]),
                            ),
                          ),
                        ),
                      ],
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
                        width: 38,
                        height: 38,
                        fit: BoxFit.cover,
                        gaplessPlayback: true,
                        filterQuality: FilterQuality.medium,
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
