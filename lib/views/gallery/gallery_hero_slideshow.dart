part of 'gallery_page.dart';

/// Auto-rotating "featured memory" card above the grid.
///
/// Extracted from [_GalleryGridViewState] so its 5s [Timer] only rebuilds
/// this card — previously every tick called `setState` on the whole grid
/// state and relaid out the entire `CustomScrollView` + visible photo cards.
class HeroSlideshowCard extends StatefulWidget {
  final List<GalleryImageItem> images;
  final GalleryController galleryController;
  final ValueNotifier<int>? activeTab;

  /// Key for the card's visible surface (inside its outer padding). The
  /// Gallery guide measures this so its spotlight hugs the card, not the
  /// whole sliver slot.
  final Key? surfaceKey;

  const HeroSlideshowCard({
    super.key,
    required this.images,
    required this.galleryController,
    this.activeTab,
    this.surfaceKey,
  });

  @override
  State<HeroSlideshowCard> createState() => _HeroSlideshowCardState();
}

class _HeroSlideshowCardState extends State<HeroSlideshowCard>
    with WidgetsBindingObserver {
  int _heroIndex = 0;
  Timer? _heroTimer;

  /// Mirrors the app's foreground state so lifecycle callbacks stay
  /// idempotent — we never restart an already-running timer or double-stop.
  bool _appResumed = true;

  @override
  void initState() {
    super.initState();
    // The 5s rotation keeps firing while the app is backgrounded on some
    // platforms; observe the lifecycle so it pauses off-screen.
    WidgetsBinding.instance.addObserver(this);
    widget.activeTab?.addListener(_onTabChanged);
    final tab = widget.activeTab;
    if (tab == null || tab.value == 1) {
      _startHeroTimer();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Pause while the app is backgrounded; restart on return. While a
    // route is pushed on top (lightbox / highlights slideshow) the tick
    // guard in [_startHeroTimer] keeps rotation quiet instead.
    if (state == AppLifecycleState.resumed) {
      if (_appResumed) return;
      _appResumed = true;
      final tab = widget.activeTab;
      if (tab == null || tab.value == 1) _startHeroTimer();
    } else {
      if (!_appResumed) return;
      _appResumed = false;
      _heroTimer?.cancel();
    }
  }

  void _onTabChanged() {
    final isVisible = widget.activeTab?.value == 1;
    if (isVisible) {
      _startHeroTimer();
    } else {
      _heroTimer?.cancel();
    }
  }

  void _startHeroTimer() {
    _heroTimer?.cancel();
    if (widget.images.isEmpty) return;
    _heroTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || widget.images.isEmpty) return;
      // Another route on top (the lightbox or the highlights slideshow):
      // skip ticking while this card's route is not the current one.
      if (ModalRoute.of(context)?.isCurrent != true) return;
      setState(() {
        _heroIndex = (_heroIndex + 1) % widget.images.length;
      });
    });
  }

  @override
  void didUpdateWidget(covariant HeroSlideshowCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(widget.images, oldWidget.images)) {
      _heroIndex = 0;
      _startHeroTimer();
    }
  }

  @override
  void dispose() {
    _heroTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    widget.activeTab?.removeListener(_onTabChanged);
    super.dispose();
  }

  Widget _heroCard(LanguageProvider lang) {
    if (widget.images.isEmpty) return const SizedBox.shrink();
    final item = widget.images[_heroIndex % widget.images.length];
    final isDesktop = Responsive.isDesktop(context);
    final hPad = isDesktop ? 32.0 : 16.0;

    return Padding(
      padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 8),
      child: Semantics(
        button: true,
        label: lang.t('gallery_highlights'),
        child: KeyedSubtree(
          key: widget.surfaceKey,
          child: HoverBuilder(
            builder: (context, hovered) => Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                mouseCursor: SystemMouseCursors.click,
                onTap: () {
                  final shuffled = List<GalleryImageItem>.of(widget.images)
                    ..shuffle();
                  Navigator.of(context).push(
                    fadeRoute(
                      HighlightSlideshow(
                        images: shuffled,
                        galleryController: widget.galleryController,
                      ),
                    ),
                  );
                },
                child: Container(
                  padding: EdgeInsets.all(isDesktop ? 18 : 14),
                  decoration: BoxDecoration(
                    color: AppColors.paper,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: hovered
                          ? AppColors.gold.withValues(alpha: 0.7)
                          : AppColors.sandBorder,
                      width: hovered ? 1.2 : 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.warmDark.withValues(
                          alpha: hovered ? 0.10 : 0.04,
                        ),
                        blurRadius: hovered ? 18 : 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: 100,
                        child: Row(
                          children: [
                            _heroPhotoStack(item),
                            SizedBox(width: isDesktop ? 24 : 18),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    lang.t('gallery_highlights_title'),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: isDesktop ? 15 : 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.copper,
                                    ),
                                  ),
                                  if (isDesktop) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                      '${widget.images.length} ${lang.t('gallery_photos')}',
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        color: AppColors.muted,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            if (isDesktop)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.copper,
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.play_arrow_rounded,
                                      color: AppColors.paper,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      lang.t('gallery_tap_to_play'),
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.paper,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            else
                              Container(
                                width: 38,
                                height: 38,
                                decoration: const BoxDecoration(
                                  color: AppColors.copper,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.chevron_right_rounded,
                                  color: AppColors.paper,
                                  size: 22,
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (!isDesktop) ...[
                        const SizedBox(height: 10),
                        // Explicit affordance: the card is the "play all"
                        // entry point, so name the action instead of relying
                        // on the play badge and chevron alone.
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            const Icon(
                              Icons.play_circle_outline_rounded,
                              size: 15,
                              color: AppColors.copper,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              lang.t('gallery_tap_to_play'),
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.copper,
                                letterSpacing: 0.1,
                              ),
                            ),
                          ],
                        ),
                      ],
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

  /// Three fanned photo cards (like a loose hand of photographs) instead
  /// of one swapping thumbnail. The front card shows the current
  /// _heroIndex photo with a play badge; the two behind it peek out from
  /// the corner, rotated slightly, so the stack reads as "there's more."
  Widget _heroPhotoStack(GalleryImageItem frontItem) {
    final count = widget.images.length;
    final backItem = count > 2 ? widget.images[(_heroIndex + 2) % count] : null;
    final midItem = count > 1 ? widget.images[(_heroIndex + 1) % count] : null;

    return SizedBox(
      width: 116,
      height: 100,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (backItem != null)
            Positioned(
              left: 0,
              top: 14,
              child: Transform.rotate(
                angle: -0.22,
                child: _stackPhoto(backItem, size: 72, opacity: 0.55),
              ),
            ),
          if (midItem != null)
            Positioned(
              left: 16,
              top: 4,
              child: Transform.rotate(
                angle: -0.10,
                child: _stackPhoto(midItem, size: 82, opacity: 0.8),
              ),
            ),
          Positioned(
            right: 0,
            top: 0,
            child: _stackPhoto(
              frontItem,
              key: ValueKey(_heroIndex),
              size: 96,
              showPlay: true,
            ),
          ),
        ],
      ),
    );
  }

  /// A single rounded, white-bordered photo tile used inside the fan
  /// stack. [showPlay] overlays a small play badge, used only on the
  /// front-most (active) card.
  Widget _stackPhoto(
    GalleryImageItem item, {
    required double size,
    double opacity = 1,
    bool showPlay = false,
    Key? key,
  }) {
    return Opacity(
      key: key,
      opacity: opacity,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.paper, width: 3),
          boxShadow: [
            BoxShadow(
              color: AppColors.viewerBackground.withValues(alpha: 0.25),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                item.path,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.high,
                cacheWidth: ImageDecode.width(200, context),
                errorBuilder: (c, e, s) => Container(
                  color: AppColors.cream,
                  child: const Icon(
                    Icons.photo_outlined,
                    size: 22,
                    color: AppColors.muted,
                  ),
                ),
              ),
              if (showPlay)
                Center(
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: const BoxDecoration(
                      color: AppColors.copper,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.play_arrow_rounded,
                      color: AppColors.paper,
                      size: 18,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    return _heroCard(lang);
  }
}
