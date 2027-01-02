part of 'gallery_page.dart';

class GalleryGridView extends StatefulWidget {
  final List<GalleryImageItem> images;
  final ScrollController? controller;
  final ValueNotifier<int>? activeTab;

  /// Bumped by the shell's top-bar `?` to replay the Gallery tour. Auto-open
  /// on first visit still runs through [activeTab]; this only re-opens a tour
  /// the visitor has already seen or skipped.
  final ValueListenable<int>? guideRequests;

  final GalleryController galleryController;
  final Animation<double>? entrance;
  const GalleryGridView({
    super.key,
    required this.images,
    this.controller,
    this.activeTab,
    this.guideRequests,
    required this.galleryController,
    this.entrance,
  });

  @override
  State<GalleryGridView> createState() => _GalleryGridViewState();
}

class _GalleryGridViewState extends State<GalleryGridView> {
  static const int _pageSize = 24;

  GalleryGroup? _selectedGroup;
  // Search text the visitor typed. Empty string = no search filter.
  String _searchQuery = '';
  int _visibleCount = _pageSize;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  late final Listenable _searchBarListenable = Listenable.merge([
    _searchFocus,
    _searchController,
  ]);
  Timer? _searchDebounce;

  /// Global rect source for the Gallery guide: the lit bar is the real one.
  final GlobalKey _searchBarKey = GlobalKey();

  /// Global rect source for the guide's second stop, the filter-pill row.
  final GlobalKey _filterPillsKey = GlobalKey();

  /// Global rect source for the gold Huling Araw pill the second stop names.
  final GlobalKey _hulingArawKey = GlobalKey();

  /// Published to the guide once the pill row has slid the gold pill into
  /// view, so it can ring it inside the lit row. Null until measured.
  final ValueNotifier<Rect?> _hulingArawRect = ValueNotifier<Rect?>(null);

  /// Global rect source for the guide's third stop, the featured slideshow
  /// card. Attached to the card's surface, inside its own padding, so the
  /// hole hugs the card rather than the whole sliver slot.
  final GlobalKey _featuredCardKey = GlobalKey();

  /// Published to the guide so the third stop's hole can appear once the
  /// card has been scrolled on screen (short viewports).
  final ValueNotifier<Rect?> _featuredCardRect = ValueNotifier<Rect?>(null);

  /// One-shot guard so the guide is scheduled at most once per grid instance.
  bool _galleryGuideCheckStarted = false;

  // Tracks whether the filter-pill row can still scroll further right,
  // so the edge fade only shows when it's actually true — not as a
  // permanent decoration that lingers even at the end of the list.
  final ScrollController _pillsScrollController = ScrollController();
  final ValueNotifier<bool> _pillsCanScrollMore = ValueNotifier<bool>(false);

  // Featured-memory rotation lives in [HeroSlideshowCard] so its 5s timer
  // never rebuilds this grid state.

  Widget _searchBar(LanguageProvider lang) {
    final isDesktop = Responsive.isDesktop(context);
    final hPad = Responsive.horizontalPadding(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 16),
      child: Align(
        alignment: isDesktop ? Alignment.center : Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: isDesktop ? 680 : double.infinity,
          ),
          child: ListenableBuilder(
            listenable: _searchBarListenable,
            builder: (context, _) {
              final focused = _searchFocus.hasFocus;
              return AnimatedContainer(
                key: _searchBarKey,
                duration: AppMotion.fast,
                curve: AppMotion.easeOut,
                height: 50,
                decoration: AppDecorations.searchField(focused: focused),
                child: TextField(
                  controller: _searchController,
                  focusNode: _searchFocus,
                  onChanged: _onSearchChanged,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14.5,
                    color: AppColors.warmDark,
                  ),
                  decoration: InputDecoration(
                    hintText: lang.t('gallery_search_hint'),
                    hintStyle: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14.5,
                      color: AppColors.muted,
                    ),
                    prefixIcon: Padding(
                      padding: const EdgeInsets.only(left: 14, right: 8),
                      child: Icon(
                        Icons.search_rounded,
                        size: 21,
                        color: focused ? AppColors.sage : AppColors.muted,
                      ),
                    ),
                    prefixIconConstraints: const BoxConstraints(
                      minWidth: 42,
                      minHeight: 42,
                    ),
                    suffixIcon:
                        _searchController.text.isEmpty && _searchQuery.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: AppColors.muted,
                            ),
                            onPressed: () {
                              _searchDebounce?.cancel();
                              _searchController.clear();
                              setState(() {
                                _searchQuery = '';
                                _visibleCount = _pageSize;
                              });
                            },
                          ),
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedErrorBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 4,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// Full-capsule category pills — "Lahat" (all) plus one per category.
  Widget _filterPills(LanguageProvider lang) {
    final isDesktop = Responsive.isDesktop(context);
    final hPad = Responsive.horizontalPadding(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          SizedBox(
            key: _filterPillsKey,
            height: 50,
            width: double.infinity,
            child: ValueListenableBuilder<bool>(
              valueListenable: _pillsCanScrollMore,
              builder: (context, canScrollMore, child) => ShaderMask(
                shaderCallback: (bounds) {
                  final fadeStart = bounds.width > 0
                      ? (1.0 - 12.0 / bounds.width).clamp(0.95, 0.99)
                      : 0.96;
                  return LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      AppColors.paper,
                      AppColors.paper,
                      canScrollMore
                          ? AppColors.paper.withValues(alpha: 0.20)
                          : AppColors.paper,
                    ],
                    stops: [0.0, fadeStart, 1.0],
                  ).createShader(bounds);
                },
                blendMode: BlendMode.dstIn,
                child: child,
              ),
              child: ListView.separated(
                controller: _pillsScrollController,
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(top: 2, bottom: 12, right: 16),
                itemCount: _groups.length + 1,
                separatorBuilder: (_, _) => SizedBox(width: isDesktop ? 8 : 6),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return _filterPill(
                      label: lang.t('gallery_all'),
                      selected: _selectedGroup == null,
                      onTap: () => _selectGroup(null),
                    );
                  }
                  final group = _groups[index - 1];
                  return _filterPill(
                    label: lang.t(group.key),
                    selected: _selectedGroup == group,
                    onTap: () => _onFilterTap(group),
                    isRemembrances: group == GalleryGroup.remembrances,
                    key: group == GalleryGroup.remembrances
                        ? _hulingArawKey
                        : null,
                  );
                },
              ),
            ),
          ),
          if (_selectedGroup != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: TextButton(
                onPressed: () {
                  _selectGroup(null);
                  if (_pillsScrollController.hasClients) {
                    _pillsScrollController.jumpTo(0);
                  }
                },
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  lang.t('gallery_clear_all'),
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.sage,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _filterPill({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    bool isRemembrances = false,
    Key? key,
  }) {
    const activeFill = AppColors.botanicalGreen;
    const activeText = AppColors.linen;
    final unselectedBg = isRemembrances
        ? AppColors.sage.withValues(alpha: 0.10)
        : AppColors.paper;
    final unselectedTextColor = isRemembrances
        ? AppColors.sageDark
        : AppColors.warmDark;
    final pillRadius = AppRadii.pillRadius;

    return HoverBuilder(
      builder: (context, hovered) => PressableScale(
        child: Material(
          key: key,
          color: Colors.transparent,
          borderRadius: pillRadius,
          child: InkWell(
            borderRadius: pillRadius,
            mouseCursor: SystemMouseCursors.click,
            onTap: onTap,
            child: AnimatedContainer(
              duration: AppMotion.fast,
              curve: AppMotion.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: selected
                    ? activeFill
                    : (hovered
                          ? (isRemembrances
                                ? AppColors.sage.withValues(alpha: 0.22)
                                : AppColors.fieldFill)
                          : unselectedBg),
                borderRadius: pillRadius,
                border: Border.all(
                  color: selected
                      ? activeFill
                      : AppBorders.hairlineColor,
                  width: AppBorders.hairlineWidth,
                ),
              ),
              alignment: Alignment.center,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isRemembrances) ...[
                    Icon(
                      Icons.local_fire_department_rounded,
                      size: 13,
                      color: selected ? activeText : unselectedTextColor,
                    ),
                    const SizedBox(width: 4),
                  ],
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12.5,
                      fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
                      height: 1.2,
                      color: selected ? activeText : unselectedTextColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _selectGroup(GalleryGroup? group) {
    if (_selectedGroup != group) {
      AppMotion.selectionHaptic();
    }
    setState(() {
      _selectedGroup = group;
      _visibleCount = _pageSize;
      if (_selectedGroup != GalleryGroup.remembrances) {
        widget.galleryController.resetUnlocked();
      }
    });
  }

  Future<void> _onFilterTap(GalleryGroup group) async {
    if (group == GalleryGroup.remembrances && _selectedGroup != group) {
      final lit = await Navigator.of(context).push<bool>(
        fadeRoute(
          const CandleGate(),
          duration: const Duration(milliseconds: 400),
          animate: true,
        ),
      );
      if (lit != true || !mounted) return;
    }
    _selectGroup(_selectedGroup == group ? null : group);
  }

  /// Section header: "Mga alaala" on the left, photo count on the right.
  /// The title yields via [Expanded] so long translations can never push
  /// the count (or the row) past the edge — this overflowed 14px in wide
  /// test fonts once image counts loaded in.
  Widget _listHeader(LanguageProvider lang, int count) {
    final hPad = Responsive.horizontalPadding(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(hPad, 22, hPad, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              lang.t('gallery_all_photos_label'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'PlayfairDisplay',
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.warmDeep,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$count ${lang.t('gallery_photos')}',
            maxLines: 1,
            style: const TextStyle(fontSize: 13, color: AppColors.warmMid),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _pillsScrollController.addListener(_updatePillsFade);
    widget.guideRequests?.addListener(_onGuideRequested);
    // Check once after the first frame, in case there are enough pills
    // to overflow even before the user touches the row. Also precache the
    // exact top 6 shuffled photos while mounted offstage so the first-visit
    // entrance renders every visible tile synchronously with zero pop-in.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updatePillsFade();
      _precacheInitialShuffledTiles();
    });
    // One fixed shuffle order per page instance: the "Lahat na Larawan"
    // grid shows the photos in a mixed-up order instead of the sorted
    // source order. Built once in initState so the grid doesn't reshuffle
    // on filter/search setStates.
    _shuffleRandom = math.Random();
  }

  Future<void> _precacheInitialShuffledTiles() async {
    if (!mounted) return;
    final ctx = context;
    final screenWidth = MediaQuery.sizeOf(ctx).width;
    final isDesktop = Responsive.isDesktop(ctx);
    final hPad = Responsive.horizontalPadding(ctx);
    final columns = _columnsFor(screenWidth);
    final spacing = isDesktop ? 16.0 : 12.0;
    final pageWidth = math.min(screenWidth, Responsive.contentMaxWidth(ctx));
    final tileWidth =
        (pageWidth - hPad * 2 - spacing * (columns - 1)) / columns;

    final visible = _shuffledImages
        .where((i) => i.group != GalleryGroup.remembrances)
        .take(6)
        .toList(growable: false);

    for (var i = 0; i < visible.length; i++) {
      if (!mounted) return;
      final aspect = _PhotoCard._aspectRatioFor(i);
      final tileHeight = tileWidth / aspect;
      final decodeByHeight = tileHeight >= tileWidth;
      try {
        await precacheImage(
          ResizeImage(
            AssetImage(visible[i].path),
            width: decodeByHeight ? null : ImageDecode.width(tileWidth, ctx),
            height: decodeByHeight ? ImageDecode.height(tileHeight, ctx) : null,
          ),
          ctx,
        );
      } catch (_) {}
    }
  }

  @override
  void didUpdateWidget(covariant GalleryGridView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.guideRequests, widget.guideRequests)) {
      oldWidget.guideRequests?.removeListener(_onGuideRequested);
      widget.guideRequests?.addListener(_onGuideRequested);
    }
    if (!identical(oldWidget.images, widget.images)) {
      _visibleCount = _pageSize;
    }
  }

  /// The top-bar `?` asked for the tour again. Unlike the first-visit path
  /// this ignores the "seen" flag — the button is an explicit request.
  void _onGuideRequested() {
    _maybeShowGalleryGuide(replay: true);
  }

  void _maybeShowGalleryGuide({bool replay = false}) {
    if (!replay && _galleryGuideCheckStarted) return;
    if (widget.activeTab?.value != 1) return;
    _galleryGuideCheckStarted = true;

    // The next frame has the tab laid out (and, in the shell, the scroll
    // reset queued). `_openGalleryGuide` still re-checks the rect and brings
    // the bar back if the grid was scrolled down.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _openGalleryGuide(replay: replay),
    );
    // The notifier listener can fire outside a frame (as in tests), so make
    // sure the callback above actually gets a frame to run at.
    WidgetsBinding.instance.scheduleFrame();
  }

  Future<void> _openGalleryGuide({bool replay = false}) async {
    if (!mounted || widget.activeTab?.value != 1) {
      if (!replay) _galleryGuideCheckStarted = false;
      return;
    }

    if (!replay) {
      final seen = await const GuideRepository.gallery().hasSeen();
      if (!mounted || seen || widget.activeTab?.value != 1) return;
    }

    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) {
      // Another overlay is on top (for example the homepage guide is still
      // fading out). Let the visitor re-enter the tab to try again.
      if (!replay) _galleryGuideCheckStarted = false;
      return;
    }

    final rect = _paddedControlRect(_searchBarKey, h: 6, v: 4);
    if (rect == null) {
      // The search bar is the first stop, so it has to be on screen before
      // the tour opens: scroll the grid back to the top, then measure again
      // once the jump has been laid out (a few frames at most).
      final barContext = _searchBarKey.currentContext;
      if (barContext != null && barContext.mounted) {
        // Back to the top of the page, so the tour starts on the same view a
        // first-time visitor sees (header, search bar, then the pills).
        final scrollable = Scrollable.maybeOf(barContext);
        if (scrollable != null) {
          scrollable.position.jumpTo(scrollable.position.minScrollExtent);
        } else {
          Scrollable.ensureVisible(
            barContext,
            alignment: 0,
            duration: Duration.zero,
          );
        }
      }
      _pushGalleryGuideWhenVisible(replay: replay);
      return;
    }

    _pushGalleryGuide(rect);
  }

  /// Waits for the search bar to be laid out on screen after the scroll, then
  /// opens the tour on it. Gives up after a few frames rather than pushing a
  /// guide with a hole in the wrong place.
  void _pushGalleryGuideWhenVisible({required bool replay, int attempts = 3}) {
    if (!mounted) return;
    final rect = _paddedControlRect(_searchBarKey, h: 6, v: 4);
    if (rect != null) {
      _pushGalleryGuide(rect);
      return;
    }
    if (attempts <= 0) {
      // Still not laid out (tab fade, first frame): let a later visit try
      // again instead of leaving the one-shot flag stuck on.
      if (!replay) _galleryGuideCheckStarted = false;
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _pushGalleryGuideWhenVisible(replay: replay, attempts: attempts - 1);
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  /// A spotlighted control's global rect, or null when it is not laid out or
  /// not on screen — so the scrim never cuts a hole in the wrong place.
  Rect? _controlRect(GlobalKey key) {
    final box = key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    final topLeft = box.localToGlobal(Offset.zero);
    final rect = topLeft & box.size;
    final screen = Offset.zero & MediaQuery.sizeOf(context);
    if (rect.top < 0 || rect.bottom > screen.height) return null;
    return rect;
  }

  Rect? _paddedControlRect(GlobalKey key, {double h = 6, double v = 4}) {
    final raw = _controlRect(key);
    if (raw == null) return null;
    return Rect.fromLTRB(
      raw.left - h,
      raw.top - v,
      raw.right + h,
      raw.bottom + v,
    );
  }

  /// Trims the vertical shadow headroom (top: 2, bottom: 12) inside the
  /// filter-pill ListView so the spotlight outline hugs the 36px chips.
  Rect? _filterPillsSpotlightRect() {
    final raw = _controlRect(_filterPillsKey);
    if (raw == null) return null;
    return Rect.fromLTRB(
      raw.left - 8,
      raw.top + 2 - 4,
      raw.right + 8,
      raw.bottom - 12 + 4,
    );
  }

  void _pushGalleryGuide(Rect searchBarRect) {
    if (!mounted) return;
    // Measure now: on phones and desktop the card is already on screen with
    // room for the bubble, so the third stop opens with its hole in place
    // instead of flashing the full-screen fallback while it waits for a
    // scroll.
    _featuredCardRect.value = _featuredRectOnScreen(_featuredCardKey);
    Navigator.of(context)
        .push(
          fadeRoute(
            GuidePage(
              tour: GuideTour.gallery,
              searchBarRect: searchBarRect,
              // Null if the row is below the fold; the second stop then falls
              // back to a full-screen scrim instead of a misplaced hole.
              filterPillsRect: _filterPillsSpotlightRect(),
              onFilterPillsShown: _revealFilterPills,
              hulingArawRect: _hulingArawRect,
              onFeaturedCardShown: _revealFeaturedCard,
              featuredCardRect: _featuredCardRect,
            ),
            opaque: false,
          ),
        )
        .then((_) => _resetFilterPillsScroll());
  }

  /// Returns the filter-pill row to its default start alignment so "Huling
  /// Araw" stays at the end until the visitor scrolls sideways themselves.
  void _resetFilterPillsScroll() {
    if (!mounted || !_pillsScrollController.hasClients) return;
    if (_pillsScrollController.position.pixels != 0) {
      _pillsScrollController.jumpTo(0);
    }
  }

  /// Vertical room the guide bubble needs under a lit control. A card lower
  /// than this is scrolled to the top of the grid so its copy still fits.
  static const double _bubbleRoom = 200;

  /// Like [_controlRect], but also null when there is not enough room left
  /// under the control for the guide bubble — the third stop then shows the
  /// full-screen fallback until the card has been scrolled up.
  Rect? _featuredRectOnScreen(GlobalKey key) {
    final rect = _paddedControlRect(key, h: 6, v: 5);
    if (rect == null) return null;
    final screenHeight = MediaQuery.sizeOf(context).height;
    return rect.bottom + _bubbleRoom <= screenHeight ? rect : null;
  }

  /// Slides the pill row to the end when the guide reaches its second stop,
  /// so the gold Huling Araw pill is actually visible under the cut-out
  /// instead of sitting off-screen. Only the row scrolls, so the measured
  /// screen rect (and therefore the hole) stays correct.
  void _revealFilterPills() {
    // The search and pill holes are measured with the page at the top. If
    // the featured stop scrolled the grid (short viewports), jump back first
    // so the row is where the hole expects it.
    final pillsContext = _filterPillsKey.currentContext;
    final page = pillsContext == null ? null : Scrollable.maybeOf(pillsContext);
    if (page != null && page.position.pixels > page.position.minScrollExtent) {
      page.position.jumpTo(page.position.minScrollExtent);
    }
    final controller = _pillsScrollController;
    if (!controller.hasClients) {
      _publishHulingArawRect();
      return;
    }
    // A lazy ListView only estimates its full extent until the far end has
    // been laid out. Jump to the end, then clamp on the next frame if the
    // estimate overshot, so the row never rests in blank trailing space.
    controller.jumpTo(controller.position.maxScrollExtent);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !controller.hasClients) return;
      final max = controller.position.maxScrollExtent;
      if (controller.position.pixels > max + 0.5) {
        controller.jumpTo(max);
      }
      _publishHulingArawRect();
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  /// Tells the guide where the gold pill ended up, so it can ring it inside
  /// the lit row. Measured after the row's slide has been laid out — a rect
  /// taken mid-animation would point at the wrong pill.
  void _publishHulingArawRect() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _hulingArawRect.value = _controlRect(_hulingArawKey);
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  /// Brings the featured card fully on screen for the third stop. On phones
  /// it already is, so nothing moves; on short/landscape viewports the grid
  /// scrolls it up, then the hole follows the measured position.
  void _revealFeaturedCard() {
    final cardContext = _featuredCardKey.currentContext;
    if (cardContext == null || !cardContext.mounted) {
      _publishFeaturedCardRect();
      return;
    }
    // Already fully visible with room for the bubble: the push-time rect is
    // still right and moving the page would be a needless jolt.
    if (_featuredRectOnScreen(_featuredCardKey) != null) {
      _publishFeaturedCardRect();
      return;
    }
    Scrollable.ensureVisible(
      cardContext,
      alignment: 0,
      duration: Duration.zero,
    ).then((_) => _publishFeaturedCardRect());
  }

  void _publishFeaturedCardRect() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _featuredCardRect.value = _featuredRectOnScreen(_featuredCardKey);
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  void _updatePillsFade() {
    if (!mounted) return;
    if (!_pillsScrollController.hasClients) return;
    final position = _pillsScrollController.position;
    // "Can scroll more" means we're not already within half a pixel of
    // the end — a small epsilon avoids float-precision flicker right at
    // the boundary.
    final canScrollMore = position.maxScrollExtent - position.pixels > 0.5;
    if (canScrollMore != _pillsCanScrollMore.value) {
      _pillsCanScrollMore.value = canScrollMore;
    }
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    if (value.isEmpty) {
      if (_searchQuery.isNotEmpty || _visibleCount != _pageSize) {
        setState(() {
          _searchQuery = '';
          _visibleCount = _pageSize;
        });
      }
      return;
    }
    _searchDebounce = Timer(const Duration(milliseconds: 180), () {
      if (!mounted || _searchQuery == value) return;
      setState(() {
        _searchQuery = value;
        _visibleCount = _pageSize;
      });
    });
  }

  late final math.Random _shuffleRandom;

  /// Cached playable images & available groups so rebuilds don't allocate
  /// fresh lists (which previously caused HeroSlideshowCard to reset its timer).
  List<GalleryImageItem>? _cachedPlayableSource;
  late List<GalleryImageItem> _cachedPlayableImages;
  List<GalleryImageItem>? _cachedGroupsSource;
  late List<GalleryGroup> _cachedGroups;

  List<GalleryImageItem>? _cachedFilteredSource;
  GalleryGroup? _cachedFilteredGroup;
  String? _cachedFilteredQuery;
  AppLanguage? _cachedFilteredLang;
  late List<GalleryImageItem> _cachedFiltered;

  /// The photos in shuffled order — computed once, then reused so every
  /// rebuild shows the same mixed order.
  late final List<GalleryImageItem> _shuffledImages = () {
    final list = List<GalleryImageItem>.of(widget.images);
    list.shuffle(_shuffleRandom);
    return list;
  }();

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchFocus.dispose();
    widget.guideRequests?.removeListener(_onGuideRequested);
    _hulingArawRect.dispose();
    _featuredCardRect.dispose();
    _pillsCanScrollMore.dispose();
    _searchController.dispose();
    _pillsScrollController.dispose();
    super.dispose();
  }

  List<GalleryImageItem> _filteredFor(LanguageProvider lang) {
    if (identical(_cachedFilteredSource, widget.images) &&
        _cachedFilteredGroup == _selectedGroup &&
        _cachedFilteredQuery == _searchQuery &&
        _cachedFilteredLang == lang.language) {
      return _cachedFiltered;
    }
    _cachedFilteredSource = widget.images;
    _cachedFilteredGroup = _selectedGroup;
    _cachedFilteredQuery = _searchQuery;
    _cachedFilteredLang = lang.language;

    // "All" deliberately excludes Remembrances — those locked photos only
    // appear once the visitor explicitly taps that category (and passes
    // the candle gate), not mixed anonymously into the general grid. It
    // also shows the photos in shuffled order (one fixed order per visit);
    // a specific category keeps the source order so related photos stay
    // together.
    final byGroup = _selectedGroup == null
        ? _shuffledImages
              .where((i) => i.group != GalleryGroup.remembrances)
              .toList(growable: false)
        : widget.images
              .where((i) => i.group == _selectedGroup)
              .toList(growable: false);

    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      _cachedFiltered = byGroup;
      return _cachedFiltered;
    }

    _cachedFiltered = byGroup
        .where((item) {
          final group = lang.t(item.group.key).toLowerCase();
          final location = lang.t(item.location ?? 'loc_lipa').toLowerCase();
          return group.contains(query) || location.contains(query);
        })
        .toList(growable: false);
    return _cachedFiltered;
  }

  /// Photos that may auto-play in the highlights slideshow; the final-day
  /// Remembrances are deliberately kept out of it.
  List<GalleryImageItem> get _playableImages {
    if (!identical(_cachedPlayableSource, widget.images)) {
      _cachedPlayableSource = widget.images;
      _cachedPlayableImages = widget.images
          .where((i) => i.group != GalleryGroup.remembrances)
          .toList(growable: false);
    }
    return _cachedPlayableImages;
  }

  List<GalleryGroup> get _groups {
    if (!identical(_cachedGroupsSource, widget.images)) {
      _cachedGroupsSource = widget.images;
      _cachedGroups = GalleryGroup.values
          .where((g) => widget.images.any((i) => i.group == g))
          .toList(growable: false);
    }
    return _cachedGroups;
  }

  int _columnsFor(double width) {
    if (width >= Responsive.wideDesktopBreakpoint) return 5;
    if (width >= Responsive.desktopBreakpoint) return 4;
    if (width >= Responsive.mobileBreakpoint) return 3;
    return 2;
  }

  void _openLightbox(List<GalleryImageItem> images, int index) {
    Navigator.of(context).push(
      fadeRoute(
        GalleryLightbox(
          images: images,
          initialIndex: index,
          // Unlock consent lives in the shared GalleryController, so
          // revealing a photo here unlocks it in the grid too, and vice
          // versa.
          galleryController: widget.galleryController,
        ),
      ),
    );
  }

  Widget _buildPhotoCard(
    List<GalleryImageItem> images,
    int index,
    double tileWidth,
  ) {
    final item = images[index];
    if (item.group != GalleryGroup.remembrances) {
      return _PhotoCard(
        key: ValueKey(item.path),
        item: item,
        index: index,
        tileWidth: tileWidth,
        locked: false,
        onTap: () => _openLightbox(images, index),
      );
    }
    return ListenableBuilder(
      key: ValueKey(item.path),
      listenable: widget.galleryController,
      builder: (context, _) {
        final locked = !widget.galleryController.isUnlocked(item.path);
        return _PhotoCard(
          item: item,
          index: index,
          tileWidth: tileWidth,
          locked: locked,
          onTap: () {
            if (locked) {
              widget.galleryController.unlock(item.path);
            } else {
              _openLightbox(images, index);
            }
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final images = _filteredFor(lang);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isDesktop = Responsive.isDesktop(context);
    final hPad = Responsive.horizontalPadding(context);
    final columns = _columnsFor(screenWidth);
    final spacing = isDesktop ? 16.0 : 12.0;
    final pageWidth = math.min(
      screenWidth,
      Responsive.contentMaxWidth(context),
    );
    final gridTileWidth =
        (pageWidth - hPad * 2 - spacing * (columns - 1)) / columns;
    final visibleCount = math.min(_visibleCount, images.length);

    // primary must be false when a controller is supplied.
    return NotificationListener<ScrollUpdateNotification>(
      onNotification: (notification) {
        if (notification.depth == 0 &&
            notification.metrics.axis == Axis.vertical &&
            notification.metrics.extentAfter < 600 &&
            _visibleCount < images.length) {
          setState(() {
            _visibleCount = math.min(_visibleCount + _pageSize, images.length);
          });
        }
        return false;
      },
      child: CustomScrollView(
      controller: widget.controller,
      primary: false,
      cacheExtent: 300,
      slivers: [
        SliverToBoxAdapter(
          child: PageEntranceBeat(
            animation: widget.entrance,
            begin: 0.06,
            end: 0.62,
            offsetY: 24,
            beginScale: 0.96,
            child: _header(lang),
          ),
        ),
        // Filter pills now come right under the title, before the
        // featured-memory card.
        SliverToBoxAdapter(
          child: PageEntranceBeat(
            animation: widget.entrance,
            begin: 0.16,
            end: 0.72,
            offsetY: 18,
            child: _searchBar(lang),
          ),
        ),
        SliverToBoxAdapter(
          child: PageEntranceBeat(
            animation: widget.entrance,
            begin: 0.24,
            end: 0.80,
            offsetY: 16,
            child: _filterPills(lang),
          ),
        ),
        // Featured-memory card. Hidden while the guarded Last Day
        // photos are being viewed.
        if (_playableImages.isNotEmpty &&
            _selectedGroup != GalleryGroup.remembrances)
          SliverToBoxAdapter(
            child: PageEntranceBeat(
              animation: widget.entrance,
              begin: 0.30,
              end: 0.88,
              offsetY: 20,
              beginScale: 0.97,
              child: HeroSlideshowCard(
                images: _playableImages,
                galleryController: widget.galleryController,
                activeTab: widget.activeTab,
                surfaceKey: _featuredCardKey,
              ),
            ),
          ),
        SliverToBoxAdapter(
          child: PageEntranceBeat(
            animation: widget.entrance,
            begin: 0.36,
            end: 0.92,
            offsetY: 14,
            child: _listHeader(lang, images.length),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 0),
          sliver: isDesktop && images.length == 1
              ? SliverToBoxAdapter(
                  key: ValueKey('gallery-grid-$columns'),
                  child: Center(
                    child: SizedBox(
                      width: gridTileWidth,
                      child: PageEntranceBeat(
                        animation: widget.entrance,
                        begin: 0.40,
                        end: 0.96,
                        offsetY: 16,
                        child: _buildPhotoCard(images, 0, gridTileWidth),
                      ),
                    ),
                  ),
                )
              : SliverMasonryGrid.count(
                  key: ValueKey('gallery-grid-$columns'),
                  crossAxisCount: columns,
                  mainAxisSpacing: spacing,
                  crossAxisSpacing: spacing,
                  childCount: visibleCount,
                  itemBuilder: (context, index) {
                    final card = _buildPhotoCard(images, index, gridTileWidth);
                    if (index >= 6) return card;
                    return PageEntranceBeat(
                      animation: widget.entrance,
                      begin: (0.38 + index * 0.04).clamp(0.0, 0.72),
                      end: (0.86 + index * 0.025).clamp(0.0, 1.0),
                      offsetY: 16,
                      child: card,
                    );
                  },
                ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(height: Responsive.bottomNavClearance(context)),
        ),
      ],
      ),
    );
  }

  /// Editorial serif title and subtitle aligned across all primary tabs.
  Widget _header(LanguageProvider lang) {
    final isDesktop = Responsive.isDesktop(context);
    final hPad = Responsive.horizontalPadding(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(hPad, isDesktop ? 28 : 22, hPad, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            lang.t('nav_gallery'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'PlayfairDisplay',
              fontSize: isDesktop ? 36 : 31,
              fontWeight: FontWeight.w600,
              height: 1.08,
              letterSpacing: -0.5,
              color: AppColors.warmDeep,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            lang.t('gallery_subtitle'),
            textAlign: TextAlign.left,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              fontWeight: FontWeight.w400,
              height: 1.5,
              color: AppColors.warmMid,
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoCard extends StatelessWidget {
  final GalleryImageItem item;
  final int index;
  final double tileWidth;
  final bool locked;
  final VoidCallback onTap;

  // Cycles through varied heights so the grid reads as masonry rather
  // than uniform tiles — mimics the natural variety of real photo
  // aspect ratios until/unless real image dimensions are read per file.
  static const List<double> _aspectRatios = [0.72, 1.05, 0.85, 1.2, 0.95, 0.78];
  static double _aspectRatioFor(int index) =>
      _aspectRatios[index % _aspectRatios.length];

  const _PhotoCard({
    super.key,
    required this.item,
    required this.index,
    required this.tileWidth,
    required this.locked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final reduceMotion = AppMotion.reduceMotion(context);
    final aspectRatio = _aspectRatioFor(index);
    final tileHeight = tileWidth / aspectRatio;
    final decodeByHeight = tileHeight >= tileWidth;
    final photo = Image.asset(
      item.path,
      fit: BoxFit.cover,
      // When locked, decode a tiny 18px thumbnail so GPU bilinear upscaling
      // produces a smooth, dreamy blur with zero per-frame blur shader cost.
      cacheWidth: locked
          ? 18
          : (decodeByHeight ? null : ImageDecode.width(tileWidth, context)),
      cacheHeight: locked
          ? null
          : (decodeByHeight ? ImageDecode.height(tileHeight, context) : null),
      gaplessPlayback: true,
      filterQuality: locked ? FilterQuality.low : FilterQuality.medium,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded || reduceMotion) return child;
        return AnimatedOpacity(
          opacity: frame == null ? 0.0 : 1.0,
          duration: AppMotion.fast,
          curve: AppMotion.easeOut,
          child: child,
        );
      },
      errorBuilder: (c, e, s) => Container(
        color: AppColors.cream,
        child: const Icon(Icons.broken_image, size: 32, color: AppColors.muted),
      ),
    );

    return RepaintBoundary(
      child: Semantics(
        button: true,
        label: locked
            ? lang.t('gallery_tap_to_reveal')
            : lang.t(item.group.key),
        child: HoverBuilder(
          builder: (context, hovered) => PressableScale(
            pressedScale: 0.975,
            child: GestureDetector(
              onTap: onTap,
              child: AspectRatio(
                aspectRatio: _aspectRatioFor(index),
                child: OrnamentalCard(
                  clipBehavior: Clip.antiAlias,
                  radius: AppRadii.cardCompact,
                  borderColor: locked
                      ? AppColors.sageDark
                      : (hovered ? AppColors.cardOutline : AppColors.warmBorder),
                  borderAlpha: locked || hovered ? 1.0 : 0.24,
                  borderWidth: locked || hovered ? 1.2 : 0.8,
                  shadowOpacity: hovered ? 0.16 : 0.09,
                  shadowBlur: hovered ? 18 : 12,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const ColoredBox(color: AppColors.cream),
                      photo,
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              AppColors.viewerBackground.withValues(
                                alpha: hovered ? 0.72 : 0.65,
                              ),
                            ],
                            stops: const [0.35, 1.0],
                          ),
                        ),
                      ),
                      if (!locked)
                        Positioned(
                          left: 10,
                          right: 10,
                          bottom: 10,
                          child: IgnorePointer(
                            child: AnimatedOpacity(
                              duration: AppMotion.fast,
                              curve: AppMotion.easeOut,
                              opacity: hovered ? 1.0 : 0.88,
                              child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  lang.t(item.group.key),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.paper,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.place_rounded,
                                      size: 11,
                                      color: AppColors.goldLight,
                                    ),
                                    const SizedBox(width: 3),
                                    Expanded(
                                      child: Text(
                                        lang.t(item.location ?? 'loc_lipa'),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 10.5,
                                          color: AppColors.paper.withValues(
                                            alpha: 0.85,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    if (locked)
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            // Soft botanical sage veil matching the Huling Araw palette.
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                AppColors.leafPale.withValues(alpha: 0.42),
                                AppColors.sage.withValues(alpha: 0.76),
                              ],
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: AppColors.parchment.withValues(
                                    alpha: 0.94,
                                  ),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.sage.withValues(
                                      alpha: 0.35,
                                    ),
                                    width: 1.0,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.sageNight.withValues(
                                        alpha: 0.22,
                                      ),
                                      blurRadius: 10,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  // A small flame — the same candle that waits
                                  // behind the Last Day gate.
                                  Icons.local_fire_department_rounded,
                                  size: 19,
                                  color: AppColors.sage,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                lang.t('gallery_tap_to_reveal'),
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.linen,
                                  shadows: [
                                    Shadow(
                                      color: AppColors.sageNight,
                                      blurRadius: 5,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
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
