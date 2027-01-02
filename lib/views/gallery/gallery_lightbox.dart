part of 'gallery_page.dart';

class GalleryLightbox extends StatefulWidget {
  final List<GalleryImageItem> images;
  final int initialIndex;

  /// Shared consent state ("which Remembrance photos has the visitor
  /// consented to see") owned by GalleryController — the same source of
  /// truth the grid uses, so revealing a photo here unlocks it in the
  /// grid too, and vice versa.
  final GalleryController galleryController;

  const GalleryLightbox({
    super.key,
    required this.images,
    required this.initialIndex,
    required this.galleryController,
  });

  @override
  State<GalleryLightbox> createState() => _GalleryLightboxState();
}

class _GalleryLightboxState extends State<GalleryLightbox> {
  late final PageController _controller = PageController(
    initialPage: _clampedInitial,
  );
  final ScrollController _thumbController = ScrollController();
  late int _current = _clampedInitial;
  final Set<String> _favorites = {};

  static const double _thumbSize = 54.0;
  static const double _thumbGap = 8.0;

  int get _clampedInitial {
    if (widget.images.isEmpty) return 0;
    return widget.initialIndex.clamp(0, widget.images.length - 1);
  }

  @override
  void initState() {
    super.initState();
    // Warm the current + neighbor pages at viewer resolution so swipes
    // land on decoded bitmaps instead of janking on full-res decodes.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _precacheNeighbors(_current);
      _scrollThumbIntoView(_current, animate: false);
    });
  }

  void _scrollThumbIntoView(int index, {bool animate = true}) {
    if (!_thumbController.hasClients) return;
    final pos = _thumbController.position;
    final itemSpan = _thumbSize + _thumbGap;
    final target = (index * itemSpan) - (pos.viewportDimension - _thumbSize) / 2;
    final clamped = target.clamp(pos.minScrollExtent, pos.maxScrollExtent);
    if (animate && !AppMotion.reduceMotion(context)) {
      _thumbController.animateTo(
        clamped,
        duration: AppMotion.tab,
        curve: AppMotion.easeOut,
      );
    } else {
      _thumbController.jumpTo(clamped);
    }
  }

  int _decodeWidth(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    final stageWidth =
        (MediaQuery.sizeOf(context).width - (isDesktop ? 152 : 32)).clamp(
          1.0,
          1600.0,
        );
    return ImageDecode.width(stageWidth, context).clamp(1, 1600);
  }

  void _precacheNeighbors(int index) {
    final width = _decodeWidth(context);
    for (final i in {index - 1, index, index + 1}) {
      if (i >= 0 && i < widget.images.length) {
        precacheImage(
          ResizeImage(AssetImage(widget.images[i].path), width: width),
          context,
        );
      }
    }
  }

  void _goPrev() {
    if (_current <= 0) return;
    _controller.jumpToPage(_current - 1);
  }

  void _goNext() {
    if (_current >= widget.images.length - 1) return;
    _controller.jumpToPage(_current + 1);
  }

  void _goPrevAnimated() {
    if (_current <= 0) return;
    if (AppMotion.reduceMotion(context)) {
      _controller.jumpToPage(_current - 1);
      return;
    }
    _controller.animateToPage(
      _current - 1,
      duration: AppMotion.tab,
      curve: AppMotion.easeOut,
    );
  }

  void _goNextAnimated() {
    if (_current >= widget.images.length - 1) return;
    if (AppMotion.reduceMotion(context)) {
      _controller.jumpToPage(_current + 1);
      return;
    }
    _controller.animateToPage(
      _current + 1,
      duration: AppMotion.tab,
      curve: AppMotion.easeOut,
    );
  }

  void _unlockCurrentIfLocked() {
    if (widget.images.isEmpty) return;
    if (_isLocked(_current)) {
      setState(
        () => widget.galleryController.unlock(widget.images[_current].path),
      );
    }
  }

  bool _isLocked(int index) =>
      widget.images[index].group == GalleryGroup.remembrances &&
      !widget.galleryController.isUnlocked(widget.images[index].path);

  void _showViewerToast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              color: AppColors.paper,
            ),
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.charcoal,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _showMoreSheet(LanguageProvider lang, GalleryImageItem item) {
    final title = lang.t(item.group.key);
    final location = lang.t(item.location ?? 'loc_lipa');
    showModalBottomSheet<void>(
      context: context,
      sheetAnimationStyle: AppMotion.sheetAnimationStyle(context),
      backgroundColor: AppColors.parchment,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.stoneBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'PlayfairDisplay',
                  fontFamilyFallback: ['Times New Roman', 'serif'],
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.warmDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                location,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  color: AppColors.warmMid,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.copy_rounded,
                  color: AppColors.warmDark,
                  size: 20,
                ),
                title: Text(
                  lang.isEnglish ? 'Copy details' : 'Kopyahin ang detalye',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    color: AppColors.warmDark,
                  ),
                ),
                onTap: () {
                  Clipboard.setData(ClipboardData(text: '$title — $location'));
                  Navigator.pop(ctx);
                  _showViewerToast(
                    lang.isEnglish
                        ? 'Photo details copied'
                        : 'Nakopya ang detalye ng larawan',
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navArrow({
    required IconData icon,
    required VoidCallback onTap,
    required bool isDesktop,
    required String tooltip,
    bool enabled = true,
    double? customSize,
  }) {
    final size = customSize ?? (isDesktop ? 40.0 : 38.0);
    return PressableScale(
      enabled: enabled,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.34,
        child: Tooltip(
          message: tooltip,
          child: Material(
            color: AppColors.cream,
            shape: const CircleBorder(
              side: BorderSide(color: AppColors.stoneBorder, width: 1.0),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              customBorder: const CircleBorder(),
              mouseCursor: enabled
                  ? SystemMouseCursors.click
                  : SystemMouseCursors.basic,
              onTap: enabled ? onTap : null,
              child: SizedBox(
                width: size,
                height: size,
                child: Center(
                  child: Icon(
                    icon,
                    color: AppColors.warmDark,
                    size: isDesktop ? 24 : 22,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _actionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool primary = false,
    bool active = false,
  }) {
    final bgColor = primary
        ? AppColors.sage
        : active
        ? AppColors.rose.withValues(alpha: 0.14)
        : AppColors.cream;
    final borderColor = primary
        ? AppColors.sage
        : active
        ? AppColors.rose.withValues(alpha: 0.45)
        : AppColors.stoneBorder;
    final fgColor = primary
        ? AppColors.parchment
        : active
        ? AppColors.rose
        : AppColors.warmDark;

    final buttonRadius = BorderRadius.circular(12);
    return Expanded(
      child: PressableScale(
        child: Material(
          color: Colors.transparent,
          borderRadius: buttonRadius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            borderRadius: buttonRadius,
            mouseCursor: SystemMouseCursors.click,
            onTap: onTap,
            child: AnimatedContainer(
              duration: AppMotion.fast,
              curve: AppMotion.easeOut,
              height: 40,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: buttonRadius,
                border: Border.all(color: borderColor, width: 1.0),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 16.5, color: fgColor),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: fgColor,
                      ),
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

  @override
  void dispose() {
    _controller.dispose();
    _thumbController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    if (widget.images.isEmpty) {
      return const Scaffold(
        backgroundColor: AppColors.viewerBackground,
        body: Center(
          child: Icon(Icons.broken_image, size: 80, color: AppColors.muted),
        ),
      );
    }
    final safeIndex = _current.clamp(0, widget.images.length - 1);
    final item = widget.images[safeIndex];
    final isDesktop = Responsive.isDesktop(context);
    final isFavorited = _favorites.contains(item.path);
    final ofWord = lang.isEnglish ? 'of' : (lang.isBicol ? 'kan' : 'ng');
    final favLabel = lang.isEnglish ? 'Favorite' : 'Paborito';
    final detailsLabel = lang.isEnglish ? 'Details' : 'Detalye';
    final shareLabel = lang.isEnglish
        ? 'Share'
        : (lang.isBicol ? 'Iheras' : 'Ibahagi');

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context).pop(),
        const SingleActivator(LogicalKeyboardKey.arrowLeft): _goPrev,
        const SingleActivator(LogicalKeyboardKey.arrowRight): _goNext,
        const SingleActivator(LogicalKeyboardKey.space): _unlockCurrentIfLocked,
        const SingleActivator(LogicalKeyboardKey.enter): _unlockCurrentIfLocked,
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: AppColors.cream,
          body: Stack(
            fit: StackFit.expand,
            children: [
              PageView.builder(
                controller: _controller,
                onPageChanged: (i) {
                  setState(() => _current = i);
                  _precacheNeighbors(i);
                  _scrollThumbIntoView(i);
                },
                itemCount: widget.images.length,
                itemBuilder: (context, i) {
                  final image = widget.images[i];
                  final locked = _isLocked(i);
                  final viewer = InteractiveViewer(
                    minScale: 0.8,
                    maxScale: 3.0,
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          isDesktop ? 76 : 16,
                          isDesktop ? 64 : 74,
                          isDesktop ? 76 : 16,
                          isDesktop ? 228 : 238,
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: AppColors.parchment,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.border,
                              width: 1.0,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.warmDark.withValues(
                                  alpha: 0.12,
                                ),
                                blurRadius: 28,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(15),
                            child: Image.asset(
                              image.path,
                              fit: BoxFit.contain,
                              // Locked photos decode at 24px so bilinear
                              // upscaling creates a soft blur without a
                              // per-frame GPU ImageFiltered blur pass.
                              cacheWidth: locked ? 24 : _decodeWidth(context),
                              gaplessPlayback: true,
                              filterQuality: locked
                                  ? FilterQuality.low
                                  : FilterQuality.medium,
                              errorBuilder: (c, e, s) => const Icon(
                                Icons.broken_image,
                                size: 80,
                                color: AppColors.muted,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                  if (!locked) return viewer;
                  // Sacred photos stay softened behind a sage veil until the
                  // visitor taps to see them in full.
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      IgnorePointer(child: viewer),
                      MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => setState(
                            () => widget.galleryController.unlock(image.path),
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              // Soft botanical sage veil matching the Huling Araw palette.
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  AppColors.leafPale.withValues(alpha: 0.36),
                                  AppColors.sage.withValues(alpha: 0.72),
                                ],
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 64,
                                  height: 64,
                                  decoration: BoxDecoration(
                                    color: AppColors.parchment.withValues(
                                      alpha: 0.95,
                                    ),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.sage.withValues(
                                        alpha: 0.4,
                                      ),
                                      width: 1.2,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.sageNight.withValues(
                                          alpha: 0.32,
                                        ),
                                        blurRadius: 22,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.local_fire_department_rounded,
                                    size: 32,
                                    color: AppColors.sage,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.sageDark.withValues(
                                      alpha: 0.78,
                                    ),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: AppColors.leafPale.withValues(
                                        alpha: 0.35,
                                      ),
                                      width: 0.9,
                                    ),
                                  ),
                                  child: Text(
                                    lang.t('gallery_tap_to_reveal'),
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.linen,
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: _ViewerChrome(
                  label: '${safeIndex + 1} $ofWord ${widget.images.length}',
                  onClose: () => Navigator.of(context).pop(),
                  onMore: () => _showMoreSheet(lang, item),
                ),
              ),

              if (_isLocked(safeIndex))
                Align(
                  alignment: Alignment.bottomCenter,
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _navArrow(
                            icon: Icons.chevron_left_rounded,
                            onTap: _goPrevAnimated,
                            isDesktop: isDesktop,
                            tooltip: 'Previous (←)',
                            enabled: safeIndex > 0,
                          ),
                          const SizedBox(width: 14),
                          _navArrow(
                            icon: Icons.chevron_right_rounded,
                            onTap: _goNextAnimated,
                            isDesktop: isDesktop,
                            tooltip: 'Next (→)',
                            enabled: safeIndex < widget.images.length - 1,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              if (!_isLocked(safeIndex))
                Align(
                  alignment: Alignment.bottomCenter,
                  child: SafeArea(
                    top: false,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: isDesktop ? 560 : double.infinity,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: AppShadows.floating,
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.fromLTRB(
                                14,
                                16,
                                14,
                                10,
                              ),
                              decoration: AppDecorations.frostedChrome(
                                radius: 24,
                                highContrast: MediaQuery.highContrastOf(
                                  context,
                                ),
                                boxShadow: const [],
                              ).copyWith(
                                color: MediaQuery.highContrastOf(context)
                                    ? AppColors.paper
                                    : AppColors.paper.withValues(alpha: 0.95),
                              ),
                              child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Row(
                                      children: [
                                        _navArrow(
                                          icon: Icons.chevron_left_rounded,
                                          onTap: _goPrevAnimated,
                                          isDesktop: isDesktop,
                                          tooltip: 'Previous (←)',
                                          enabled: safeIndex > 0,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                lang.t(item.group.key),
                                                style: const TextStyle(
                                                  fontFamily: 'PlayfairDisplay',
                                                  fontFamilyFallback: [
                                                    'Times New Roman',
                                                    'serif',
                                                  ],
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 21,
                                                  height: 1.15,
                                                  letterSpacing: -0.3,
                                                  color: AppColors.warmDeep,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                textAlign: TextAlign.center,
                                              ),
                                              const SizedBox(height: 4),
                                              Row(
                                                mainAxisSize: MainAxisSize.min,
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  const Icon(
                                                    Icons.location_on_outlined,
                                                    size: 14,
                                                    color: AppColors.sage,
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Flexible(
                                                    child: Text(
                                                      lang.t(
                                                        item.location ??
                                                            'loc_lipa',
                                                      ),
                                                      style: const TextStyle(
                                                        fontFamily: 'Inter',
                                                        color:
                                                            AppColors.warmMid,
                                                        fontSize: 12.5,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      textAlign:
                                                          TextAlign.center,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        _navArrow(
                                          icon: Icons.chevron_right_rounded,
                                          onTap: _goNextAnimated,
                                          isDesktop: isDesktop,
                                          tooltip: 'Next (→)',
                                          enabled:
                                              safeIndex <
                                              widget.images.length - 1,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 14),
                                    SizedBox(
                                      height: _thumbSize + 4,
                                      child: ListView.separated(
                                        controller: _thumbController,
                                        scrollDirection: Axis.horizontal,
                                        itemCount: widget.images.length,
                                        separatorBuilder: (_, _) =>
                                            const SizedBox(width: _thumbGap),
                                        itemBuilder: (context, i) {
                                          final thumb = widget.images[i];
                                          final selected = i == safeIndex;
                                          final thumbLocked = _isLocked(i);
                                          final thumbImage = Image.asset(
                                            thumb.path,
                                            width: _thumbSize,
                                            height: _thumbSize,
                                            fit: BoxFit.cover,
                                            cacheWidth: thumbLocked
                                                ? 12
                                                : ImageDecode.width(
                                                    _thumbSize,
                                                    context,
                                                  ),
                                            gaplessPlayback: true,
                                            filterQuality: thumbLocked
                                                ? FilterQuality.low
                                                : FilterQuality.medium,
                                            errorBuilder: (_, _, _) =>
                                                Container(
                                                  color: AppColors.cream,
                                                  child: const Icon(
                                                    Icons.photo_outlined,
                                                    size: 18,
                                                    color: AppColors.muted,
                                                  ),
                                                ),
                                          );

                                          return PressableScale(
                                            pressedScale: 0.94,
                                            child: GestureDetector(
                                              onTap: () {
                                                if (AppMotion.reduceMotion(
                                                  context,
                                                )) {
                                                  _controller.jumpToPage(i);
                                                } else {
                                                  _controller.animateToPage(
                                                    i,
                                                    duration: AppMotion.tab,
                                                    curve: AppMotion.easeOut,
                                                  );
                                                }
                                              },
                                              child: AnimatedOpacity(
                                                duration: AppMotion.fast,
                                                curve: AppMotion.easeOut,
                                                opacity: selected ? 1.0 : 0.62,
                                                child: Container(
                                                  width: _thumbSize,
                                                  height: _thumbSize,
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          10,
                                                        ),
                                                    border: selected
                                                        ? Border.all(
                                                            color:
                                                                AppColors.sage,
                                                            width: 2.2,
                                                          )
                                                        : Border.all(
                                                            color: AppColors
                                                                .border,
                                                            width: 1.0,
                                                          ),
                                                  ),
                                                  child: ClipRRect(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          selected ? 8 : 9,
                                                        ),
                                                    child: thumbLocked
                                                        ? Stack(
                                                            fit: StackFit
                                                                .expand,
                                                            children: [
                                                              thumbImage,
                                                              ColoredBox(
                                                                color: AppColors
                                                                    .sage
                                                                    .withValues(
                                                                      alpha:
                                                                          0.48,
                                                                    ),
                                                              ),
                                                            ],
                                                          )
                                                        : thumbImage,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Container(
                                      height: 1,
                                      color: AppColors.border,
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        _actionButton(
                                          icon: isFavorited
                                              ? Icons.favorite_rounded
                                              : Icons.favorite_border_rounded,
                                          active: isFavorited,
                                          label: favLabel,
                                          onTap: () {
                                            AppMotion.selectionHaptic();
                                            setState(() {
                                              if (isFavorited) {
                                                _favorites.remove(item.path);
                                              } else {
                                                _favorites.add(item.path);
                                              }
                                            });
                                          },
                                        ),
                                        const SizedBox(width: 8),
                                        _actionButton(
                                          icon: Icons.info_outline_rounded,
                                          label: detailsLabel,
                                          onTap: () =>
                                              _showMoreSheet(lang, item),
                                        ),
                                        const SizedBox(width: 8),
                                        _actionButton(
                                          icon: Icons.share_outlined,
                                          label: shareLabel,
                                          primary: true,
                                          onTap: () {
                                            final text =
                                                '${lang.t(item.group.key)} — ${lang.t(item.location ?? 'loc_lipa')}';
                                            Clipboard.setData(
                                              ClipboardData(text: text),
                                            );
                                            _showViewerToast(
                                              lang.isEnglish
                                                  ? 'Ready to share'
                                                  : 'Handa nang ibahagi',
                                            );
                                          },
                                        ),
                                      ],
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
            ],
          ),
        ),
      ),
    );
  }
}

/// Top overlay for the full-screen photo viewer: close icon on the left,
/// localized counter ("2 ng 70") in the center, and overflow menu on the right.
class _ViewerChrome extends StatelessWidget {
  final String label;
  final VoidCallback onClose;
  final VoidCallback onMore;

  const _ViewerChrome({
    required this.label,
    required this.onClose,
    required this.onMore,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          children: [
            _chromeIconButton(icon: Icons.close_rounded, onTap: onClose),
            Expanded(
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.parchment.withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.border,
                      width: 1.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.warmDark.withValues(alpha: 0.06),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      color: AppColors.warmDark,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            _chromeIconButton(icon: Icons.more_horiz_rounded, onTap: onMore),
          ],
        ),
      ),
    );
  }

  Widget _chromeIconButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return PressableScale(
      child: Material(
        color: AppColors.paper.withValues(alpha: 0.92),
        shape: CircleBorder(side: AppBorders.hairlineSide),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          customBorder: const CircleBorder(),
          mouseCursor: SystemMouseCursors.click,
          onTap: onTap,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Center(
              child: Icon(icon, color: AppColors.warmDark, size: 22),
            ),
          ),
        ),
      ),
    );
  }
}

