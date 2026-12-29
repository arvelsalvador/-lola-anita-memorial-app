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

  String get _durationLabel {
    final totalSeconds = widget.images.length * 5;
    final mins = totalSeconds ~/ 60;
    final secs = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  Widget _heroCard(LanguageProvider lang) {
    if (widget.images.isEmpty) return const SizedBox.shrink();
    final item = widget.images[_heroIndex % widget.images.length];
    final isDesktop = Responsive.isDesktop(context);
    final hPad = isDesktop ? 32.0 : 18.0;
    final durationText = _durationLabel;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        hPad,
        isDesktop ? 16 : 10,
        hPad,
        isDesktop ? 8 : 4,
      ),
      child: Semantics(
        button: true,
        label: lang.t('gallery_highlights'),
        child: KeyedSubtree(
          key: widget.surfaceKey,
          child: HoverBuilder(
            builder: (context, hovered) => PressableScale(
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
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
                  child: AnimatedContainer(
                    duration: AppMotion.fast,
                    curve: AppMotion.easeOut,
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop ? 24 : 18,
                      vertical: isDesktop ? 18 : 16,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.paper,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.warmDark.withValues(
                            alpha: hovered ? 0.12 : 0.08,
                          ),
                          blurRadius: hovered ? 26 : 20,
                          spreadRadius: -2,
                          offset: Offset(0, hovered ? 10 : 8),
                        ),
                        BoxShadow(
                          color: AppColors.warmDark.withValues(
                            alpha: hovered ? 0.06 : 0.04,
                          ),
                          blurRadius: hovered ? 8 : 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        _heroPhotoStack(item, durationText: durationText),
                        SizedBox(width: isDesktop ? 22 : 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'VIDEO',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.0,
                                  color: AppColors.botanicalGreen,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                lang.t('gallery_highlights_title'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: isDesktop ? 18.5 : 16.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.warmDark,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.play_arrow_rounded,
                                    size: isDesktop ? 17 : 15,
                                    color: AppColors.warmMid,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      '${lang.t('gallery_tap_to_play')}  \u00B7  $durationText',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.warmMid,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: isDesktop ? 14 : 10),
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: AppColors.sage.withValues(alpha: 0.16),
                            shape: BoxShape.circle,
                          ),
                          child: Container(
                            width: isDesktop ? 44 : 42,
                            height: isDesktop ? 44 : 42,
                            decoration: const BoxDecoration(
                              color: AppColors.sageDark,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.play_arrow_rounded,
                              color: AppColors.paper,
                              size: 24,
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
      ),
    );
  }

  /// Three fanned photo cards (like a loose hand of photographs) instead
  /// of one swapping thumbnail. The front card shows the current
  /// _heroIndex photo with a play badge; the two behind it peek out from
  /// the corner, rotated slightly, so the stack reads as "there's more."
  Widget _heroPhotoStack(
    GalleryImageItem frontItem, {
    required String durationText,
  }) {
    final scale = Responsive.isDesktop(context) ? 1.15 : 1.0;
    final count = widget.images.length;
    final backItem = count > 2 ? widget.images[(_heroIndex + 2) % count] : null;
    final midItem = count > 1 ? widget.images[(_heroIndex + 1) % count] : null;

    return SizedBox(
      width: 118 * scale,
      height: 96 * scale,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (backItem != null)
            Positioned(
              left: 0,
              top: 15 * scale,
              child: Transform.rotate(
                angle: -0.20,
                child: _stackPhoto(backItem, size: 70 * scale, opacity: 0.55),
              ),
            ),
          if (midItem != null)
            Positioned(
              left: 14 * scale,
              top: 6 * scale,
              child: Transform.rotate(
                angle: -0.09,
                child: _stackPhoto(midItem, size: 80 * scale, opacity: 0.8),
              ),
            ),
          Positioned(
            right: 0,
            top: 1,
            child: Stack(
              children: [
                AnimatedSwitcher(
                  duration: AppMotion.tab,
                  switchInCurve: AppMotion.easeOut,
                  switchOutCurve: AppMotion.easeOut,
                  child: _stackPhoto(
                    frontItem,
                    key: ValueKey(_heroIndex),
                    size: 94 * scale,
                  ),
                ),
                Positioned(
                  right: 6,
                  bottom: 6,
                  child: IgnorePointer(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.charcoal.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.play_arrow_rounded,
                            size: 11,
                            color: AppColors.paper,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            durationText,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              height: 1.1,
                              color: AppColors.paper,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// A single rounded, white-bordered photo tile used inside the fan stack.
  Widget _stackPhoto(
    GalleryImageItem item, {
    required double size,
    double opacity = 1,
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
          child: Image.asset(
            item.path,
            fit: BoxFit.cover,
            cacheWidth: ImageDecode.width(size, context),
            gaplessPlayback: true,
            filterQuality: FilterQuality.medium,
            errorBuilder: (c, e, s) => Container(
              color: AppColors.cream,
              child: const Icon(
                Icons.photo_outlined,
                size: 18,
                color: AppColors.muted,
              ),
            ),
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
