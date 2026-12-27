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
      padding: EdgeInsets.fromLTRB(
        hPad,
        isDesktop ? 10 : 6,
        hPad,
        isDesktop ? 4 : 2,
      ),
      child: Semantics(
        button: true,
        label: lang.t('gallery_highlights'),
        child: KeyedSubtree(
          key: widget.surfaceKey,
          child: HoverBuilder(
            builder: (context, hovered) => Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(isDesktop ? 20 : 16),
              child: InkWell(
                borderRadius: BorderRadius.circular(isDesktop ? 20 : 16),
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
                  padding: EdgeInsets.symmetric(
                    horizontal: isDesktop ? 22 : 12,
                    vertical: isDesktop ? 18 : 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.paper,
                    borderRadius: BorderRadius.circular(isDesktop ? 20 : 16),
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
                        blurRadius: hovered ? 16 : 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      _heroPhotoStack(item, compact: !isDesktop),
                      SizedBox(width: isDesktop ? 20 : 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                lang.t('gallery_highlights_title'),
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: isDesktop ? 18 : 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.sage,
                                ),
                              ),
                            ),
                            SizedBox(height: isDesktop ? 6 : 4),
                            if (isDesktop)
                              Text(
                                '${widget.images.length} ${lang.t('gallery_photos')}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppColors.muted,
                                ),
                              )
                            else
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.play_circle_outline_rounded,
                                    size: 13.5,
                                    color: AppColors.muted,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      lang.t('gallery_tap_to_play'),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.muted,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                      SizedBox(width: isDesktop ? 10 : 8),
                      if (isDesktop)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.sage,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.play_arrow_rounded,
                                color: AppColors.paper,
                                size: 17,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                lang.t('gallery_tap_to_play'),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.paper,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        Container(
                          width: 32,
                          height: 32,
                          decoration: const BoxDecoration(
                            color: AppColors.sage,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.chevron_right_rounded,
                            color: AppColors.paper,
                            size: 19,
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

  /// Three fanned photo cards (like a loose hand of photographs) instead
  /// of one swapping thumbnail. The front card shows the current
  /// _heroIndex photo with a play badge; the two behind it peek out from
  /// the corner, rotated slightly, so the stack reads as "there's more."
  Widget _heroPhotoStack(GalleryImageItem frontItem, {bool compact = false}) {
    final count = widget.images.length;
    final backItem = count > 2 ? widget.images[(_heroIndex + 2) % count] : null;
    final midItem = count > 1 ? widget.images[(_heroIndex + 1) % count] : null;

    return SizedBox(
      width: compact ? 84 : 118,
      height: compact ? 68 : 96,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (backItem != null)
            Positioned(
              left: 0,
              top: compact ? 11 : 15,
              child: Transform.rotate(
                angle: -0.20,
                child: _stackPhoto(
                  backItem,
                  size: compact ? 48 : 70,
                  opacity: 0.55,
                ),
              ),
            ),
          if (midItem != null)
            Positioned(
              left: compact ? 10 : 14,
              top: compact ? 4 : 6,
              child: Transform.rotate(
                angle: -0.09,
                child: _stackPhoto(
                  midItem,
                  size: compact ? 56 : 80,
                  opacity: 0.8,
                ),
              ),
            ),
          Positioned(
            right: 0,
            top: 1,
            child: _stackPhoto(
              frontItem,
              key: ValueKey(_heroIndex),
              size: compact ? 66 : 94,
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
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: AppColors.paper, width: 2),
          boxShadow: [
            BoxShadow(
              color: AppColors.viewerBackground.withValues(alpha: 0.22),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(9),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                item.path,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.high,
                errorBuilder: (c, e, s) => Container(
                  color: AppColors.cream,
                  child: const Icon(
                    Icons.photo_outlined,
                    size: 18,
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
                      color: AppColors.sage,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.play_arrow_rounded,
                      color: AppColors.paper,
                      size: 20,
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
