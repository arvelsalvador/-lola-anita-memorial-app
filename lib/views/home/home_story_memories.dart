part of 'home_page.dart';

/// The Story tab (Home tab index 0): her words, her journey, about her,
/// and the cherished memories section.
class StoryPage extends StatelessWidget {
  final ScrollController? controller;

  /// Called when the visitor taps anything that points at the gallery
  /// ("Tingnan sa Galeri", "Buksan ang mga larawan"). The home shell uses
  /// it to switch to the gallery tab.
  final VoidCallback? onOpenGallery;

  final HomeController homeController;

  const StoryPage({
    super.key,
    this.controller,
    this.onOpenGallery,
    required this.homeController,
  });

  @override
  Widget build(BuildContext context) {
    const data = HomeController.data;
    final lang = context.watch<LanguageProvider>();
    final locked = context.watch<GuideController?>()?.inputLocked ?? false;
    final isDesktop = Responsive.isDesktop(context);
    final hPad = Responsive.horizontalPadding(context);

    final wordsAndAbout = <Widget>[
      RevealOnAppear(
        id: 'label-her-words',
        index: 0,
        child: SectionLabel(lang.t('section_her_words')),
      ),
      const SizedBox(height: 6),
      RevealOnAppear(
        id: 'quote-card',
        index: 1,
        child: QuoteCard(
          quote: lang.t(data.quoteKey),
          attribution: lang.t(data.quoteAttributionKey),
        ),
      ),
      const SizedBox(height: 28),
      RevealOnAppear(
        id: 'label-about-her',
        index: 4,
        child: SectionLabel(lang.t('section_about_her')),
      ),
      const SizedBox(height: 12),
      RevealOnAppear(
        id: 'about-card',
        index: 5,
        child: AboutCard(text: lang.t(data.aboutKey), onTap: onOpenGallery),
      ),
    ];

    final journeyColumn = <Widget>[
      RevealOnAppear(
        id: 'label-her-journey',
        index: 2,
        child: SectionLabel(lang.t('section_her_journey')),
      ),
      const SizedBox(height: 12),
      RevealOnAppear(
        id: 'timeline',
        index: 3,
        child: TimelineWidget(events: data.timeline),
      ),
    ];

    final screenSize = MediaQuery.sizeOf(context);
    final heroHeight = isDesktop
        ? math.min(
            (screenSize.height * 0.68).clamp(550.0, 630.0),
            math.max(0.0, screenSize.height - _heroReservedExtent),
          )
        : (screenSize.width * 1.18 + 30).clamp(490.0, 575.0);

    return CustomScrollView(
      controller: controller,
      primary: false,
      cacheExtent: 600,
      physics: locked
          ? const NeverScrollableScrollPhysics()
          : const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: RepaintBoundary(
            child: SizedBox(
              height: heroHeight,
              child: LolaHeroHeader(model: HomeController.grandmother),
            ),
          ),
        ),
        const SliverToBoxAdapter(
          child: _HomepageDownloadAppButton(),
        ),
        SliverToBoxAdapter(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: Responsive.contentMaxWidth(context),
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  hPad,
                  isDesktop ? 14 : 6,
                  hPad,
                  Responsive.bottomNavClearance(context),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (isDesktop)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: wordsAndAbout,
                            ),
                          ),
                          const SizedBox(width: 24),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: journeyColumn,
                            ),
                          ),
                        ],
                      )
                    else ...[
                      RevealOnAppear(
                        id: 'label-her-words',
                        index: 0,
                        child: SectionLabel(lang.t('section_her_words')),
                      ),
                      const SizedBox(height: 6),
                      RevealOnAppear(
                        id: 'quote-card',
                        index: 1,
                        child: QuoteCard(
                          quote: lang.t(data.quoteKey),
                          attribution: lang.t(data.quoteAttributionKey),
                        ),
                      ),
                      const SizedBox(height: 28),
                      RevealOnAppear(
                        id: 'label-her-journey',
                        index: 2,
                        child: SectionLabel(lang.t('section_her_journey')),
                      ),
                      const SizedBox(height: 12),
                      RevealOnAppear(
                        id: 'timeline',
                        index: 3,
                        child: TimelineWidget(events: data.timeline),
                      ),
                      const SizedBox(height: 28),
                      RevealOnAppear(
                        id: 'label-about-her',
                        index: 4,
                        child: SectionLabel(lang.t('section_about_her')),
                      ),
                      const SizedBox(height: 12),
                      RevealOnAppear(
                        id: 'about-card',
                        index: 5,
                        child: AboutCard(
                          text: lang.t(data.aboutKey),
                          onTap: onOpenGallery,
                        ),
                      ),
                    ],
                    SizedBox(height: isDesktop ? 44 : 32),
                    RevealOnAppear(
                      id: 'label-cherished-memories',
                      index: 6,
                      child: SectionLabel(lang.t('section_cherished_memories')),
                    ),
                    const SizedBox(height: 14),
                    RevealOnAppear(
                      id: 'memories-section',
                      index: 7,
                      floatUp: true,
                      child: MemoriesSection(homeController: homeController),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Clean olive-and-beige pill button placed neatly below the hero on the
/// homepage so web visitors can install the PWA anytime without waiting for
/// the automatic pop-up. Automatically hides on native builds and when
/// already running in standalone installed mode.
class _HomepageDownloadAppButton extends StatelessWidget {
  const _HomepageDownloadAppButton();

  @override
  Widget build(BuildContext context) {
    final controller = InstallPromptController.shared;
    if (!controller.isEligibleDevice) return const SizedBox.shrink();

    controller.start();

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (!controller.isEligibleDevice) return const SizedBox.shrink();

        final lang = context.watch<LanguageProvider>();
        final label = lang.isEnglish
            ? 'Download App'
            : (lang.isBicol ? 'I-download an App' : 'I-download ang App');

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
          child: Center(
            child: HoverBuilder(
              builder: (context, hovered) => PressableScale(
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(999),
                    mouseCursor: SystemMouseCursors.click,
                    onTap: () => handleManualInstallTap(context),
                    child: AnimatedContainer(
                      duration: AppMotion.fast,
                      curve: AppMotion.easeOut,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        color: hovered
                            ? AppColors.sageDeep
                            : AppColors.sage,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: AppColors.sage.withValues(alpha: 0.25),
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.warmDark.withValues(
                              alpha: hovered ? 0.14 : 0.08,
                            ),
                            blurRadius: hovered ? 14 : 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const AppDownloadIcon(
                            size: 18,
                            color: AppColors.linen,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            label,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.2,
                              color: AppColors.linen,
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
      },
    );
  }
}

/// Simple white card with the "about her" story text.
class AboutCard extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  const AboutCard({super.key, required this.text, this.onTap});

  @override
  Widget build(BuildContext context) {
    return _Pressable(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.paper,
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
        padding: const EdgeInsets.all(20),
        child: Text(
          text,
          textAlign: TextAlign.left,
          style: AppTextStyles.homeContent.copyWith(
            color: AppColors.warmDark,
            height: 1.65,
          ),
        ),
      ),
    );
  }
}

/// The cherished-memories block: the memory cards. Lives on the home page
/// (the Story tab). The old filter pill row (Lahat / Buhay / Pamilya /
/// Pagdiriwang) was removed — the categories were redundant with the
/// gallery's own filters, and with them gone the "Lahat" pill had nothing
/// left to filter.
class MemoriesSection extends StatelessWidget {
  final HomeController homeController;

  const MemoriesSection({super.key, required this.homeController});

  @override
  Widget build(BuildContext context) {
    final memories = HomeController.memoriesData.memories;
    final lang = context.watch<LanguageProvider>();
    final isDesktop = Responsive.isDesktop(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width - 40;
        final useTwoColumns = isDesktop && totalWidth >= 820;
        const columnGap = 24.0;
        final cardWidth = useTwoColumns
            ? (totalWidth - columnGap) / 2
            : totalWidth;
        final photoWidth = (cardWidth * 0.38).roundToDouble();
        final textColumnWidth = cardWidth - photoWidth - 40;

        final textScaler = MediaQuery.textScalerOf(
          context,
        ).clamp(maxScaleFactor: 1.4);

        double maxContentHeight = 0;
        for (final memory in memories) {
          final h = MemoryCard.measureContentHeight(
            title: lang.t(memory.titleKey),
            body: lang.t(memory.bodyKey),
            textWidth: textColumnWidth,
            textScaler: textScaler,
          );
          if (h > maxContentHeight) {
            maxContentHeight = h;
          }
        }

        final cardHeight = math.max(
          276.0,
          (maxContentHeight + 56.0).ceilToDouble(),
        );

        if (useTwoColumns) {
          final rows = <Widget>[];
          for (var i = 0; i < memories.length; i += 2) {
            final hasSecond = i + 1 < memories.length;
            if (hasSecond) {
              rows.add(
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _StaggeredEntry(
                        key: ValueKey(memories[i].id),
                        index: i,
                        child: MemoryCard(
                          memory: memories[i],
                          index: i,
                          cardHeight: cardHeight,
                          photoWidth: photoWidth,
                        ),
                      ),
                    ),
                    const SizedBox(width: columnGap),
                    Expanded(
                      child: _StaggeredEntry(
                        key: ValueKey(memories[i + 1].id),
                        index: i + 1,
                        child: MemoryCard(
                          memory: memories[i + 1],
                          index: i + 1,
                          cardHeight: cardHeight,
                          photoWidth: photoWidth,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            } else {
              rows.add(
                Center(
                  child: SizedBox(
                    width: cardWidth,
                    child: _StaggeredEntry(
                      key: ValueKey(memories[i].id),
                      index: i,
                      child: MemoryCard(
                        memory: memories[i],
                        index: i,
                        cardHeight: cardHeight,
                        photoWidth: photoWidth,
                      ),
                    ),
                  ),
                ),
              );
            }
            if (i + 2 < memories.length) {
              rows.add(const SizedBox(height: columnGap));
            }
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: rows,
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < memories.length; i++) ...[
              _StaggeredEntry(
                key: ValueKey(memories[i].id),
                index: i,
                child: MemoryCard(
                  memory: memories[i],
                  index: i,
                  cardHeight: cardHeight,
                  photoWidth: photoWidth,
                ),
              ),
              if (i != memories.length - 1) const SizedBox(height: 16),
            ],
          ],
        );
      },
    );
  }
}

/// Botanical spray decoration for memory cards — trimmed artwork
/// band (900x221), sized prominently and centered above each card title.
class _TitleAccent extends StatelessWidget {
  final bool mirrored;
  const _TitleAccent({this.mirrored = false});

  static const _assetPath = 'assets/images/editing_images/Flower_design.png';

  /// Trimmed artwork ratio (3908x958).
  static const double _aspectRatio = 3908 / 958;
  static const double width = 185.0;
  static const double height = width / _aspectRatio;

  @override
  Widget build(BuildContext context) {
    Widget image = Image.asset(
      _assetPath,
      width: width,
      height: height,
      cacheWidth: ImageDecode.width(width, context),
      gaplessPlayback: true,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      color: AppColors.warmDark.withValues(alpha: 0.72),
      colorBlendMode: BlendMode.srcIn,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    );

    if (mirrored) {
      image = Transform.flip(flipX: true, child: image);
    }

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox(width: width, height: height, child: image),
    );
  }
}

/// Expand badge overlaid on a memory card's photo: a crisp circular white pill
/// with dark expand arrows that tells visitors the photo is tappable.
class _ExpandBadge extends StatelessWidget {
  const _ExpandBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: AppColors.paper.withValues(alpha: 0.94),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.warmDark.withValues(alpha: 0.18),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: const Center(
        child: AppExpandIcon(
          size: 15,
          color: AppColors.warmDeep,
        ),
      ),
    );
  }
}

/// Memory card with a full-bleed photo occupying roughly 38% of the
/// card, flush against one rounded edge — left on even-indexed cards,
/// right on odd-indexed ones, so the list reads as an alternating column
/// rather than a repeating row. A warm gold botanical accent, the title row,
/// and the body fill the remaining space. All cards share the same height
/// and photo dimensions, with copy vertically centered.
class MemoryCard extends StatelessWidget {
  final MemoryItem memory;
  final int index;
  final double? cardHeight;
  final double? photoWidth;

  const MemoryCard({
    super.key,
    required this.memory,
    required this.index,
    this.cardHeight,
    this.photoWidth,
  });

  static const _radius = 18.0;

  static const TextStyle _titleStyle = TextStyle(
    fontFamily: 'PlayfairDisplay',
    fontFamilyFallback: ['Times New Roman', 'serif'],
    fontSize: 19.5,
    fontWeight: FontWeight.w700,
    height: 1.2,
    color: AppColors.warmDeep,
  );

  static TextStyle get _bodyStyle => TextStyle(
    fontFamily: 'Inter',
    fontSize: 13,
    height: 1.55,
    fontWeight: FontWeight.w400,
    color: AppColors.warmDark,
  );

  static double measureContentHeight({
    required String title,
    required String body,
    required double textWidth,
    required TextScaler textScaler,
  }) {
    if (textWidth <= 0) return 0;

    final titlePainter = TextPainter(
      text: TextSpan(text: title, style: _titleStyle),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
    )..layout(maxWidth: textWidth);

    final bodyPainter = TextPainter(
      text: TextSpan(text: body, style: _bodyStyle),
      textAlign: TextAlign.left,
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
    )..layout(maxWidth: textWidth);

    final bodyHeight = bodyPainter.size.height + 18.0;
    return _TitleAccent.height +
        8 +
        titlePainter.size.height +
        8 +
        5 +
        14 +
        bodyHeight;
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final photoOnLeft = index.isEven;
    final photoRadius = BorderRadius.horizontal(
      left: photoOnLeft ? const Radius.circular(_radius) : Radius.zero,
      right: photoOnLeft ? Radius.zero : const Radius.circular(_radius),
    );

    return RepaintBoundary(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cardWidth = constraints.hasBoundedWidth
              ? constraints.maxWidth
              : MediaQuery.sizeOf(context).width - 40;
          final effectivePhotoWidth =
              photoWidth ?? (cardWidth * 0.38).roundToDouble();
          final textColumnWidth = cardWidth - effectivePhotoWidth - 40;

          final textScaler = MediaQuery.textScalerOf(
            context,
          ).clamp(maxScaleFactor: 1.4);

          final double effectiveCardHeight;
          if (cardHeight != null) {
            effectiveCardHeight = cardHeight!;
          } else {
            final contentH = measureContentHeight(
              title: lang.t(memory.titleKey),
              body: lang.t(memory.bodyKey),
              textWidth: textColumnWidth,
              textScaler: textScaler,
            );
            effectiveCardHeight = math.max(
              276.0,
              (contentH + 56.0).ceilToDouble(),
            );
          }

          // The photo is the card's only tap target — it opens a full-screen
          // preview. The rest of the card (title, body) is static text; the
          // gallery is reached from the section header instead. The expand
          // badge overlaid on the photo tells visitors it is tappable.
          final photo = Semantics(
            button: true,
            label: lang.t('memory_photo_hint'),
            child: _Pressable(
              borderRadius: photoRadius,
              onTap: () => _openMemoryPhotoPreview(context, memory: memory),
              child: Stack(
                // The slot is sized tightly by its Positioned parent in the card,
                // so expand forces the photo to fill the card's full height.
                fit: StackFit.expand,
                children: [
                  _MemoryPhoto(
                    assetPath: memory.image,
                    width: effectivePhotoWidth,
                    height: effectiveCardHeight,
                    borderRadius: photoRadius,
                  ),
                  Positioned(
                    bottom: 10,
                    left: photoOnLeft ? 10 : null,
                    right: photoOnLeft ? null : 10,
                    child: const IgnorePointer(child: _ExpandBadge()),
                  ),
                ],
              ),
            ),
          );

          final content = MediaQuery.withClampedTextScaling(
            // Elderly visitors run large accessibility font sizes; cap the
            // on-card text so it still grows with the OS setting but stays
            // readable instead of ballooning the card unpredictably.
            maxScaleFactor: 1.4,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              // Stretch so the title's TextAlign.center centres across the
              // whole column (an intrinsically sized Text would sit at the
              // start even with textAlign.center).
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Centered monochrome botanical spray above the title.
                Center(
                  child: IgnorePointer(
                    child: _TitleAccent(mirrored: !photoOnLeft),
                  ),
                ),
                const SizedBox(height: 8),
                // Bold serif heading: dark, centred.
                Text(
                  lang.t(memory.titleKey),
                  textAlign: TextAlign.center,
                  style: _titleStyle,
                ),
                const SizedBox(height: 8),
                // Delicate hairline – dot – hairline divider beneath the title.
                Center(
                  child: Row(
                    key: const ValueKey('memory-title-rule'),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 22,
                        height: 1,
                        color: AppColors.warmBorder,
                      ),
                      const SizedBox(width: 6),
                      Container(
                        width: 4,
                        height: 4,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.warmMid,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        width: 22,
                        height: 1,
                        color: AppColors.warmBorder,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                // Crisp dark body copy.
                BalancedJustifyText(
                  lang.t(memory.bodyKey),
                  textAlign: TextAlign.left,
                  style: _bodyStyle,
                ),
              ],
            ),
          );

          return Container(
            height: effectiveCardHeight,
            decoration: BoxDecoration(
              color: AppColors.paper,
              borderRadius: BorderRadius.circular(_radius),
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
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                // Pinned to both vertical edges so the photo fills the entire card height.
                Positioned(
                  top: 0,
                  bottom: 0,
                  left: photoOnLeft ? 0 : null,
                  right: photoOnLeft ? null : 0,
                  width: effectivePhotoWidth,
                  child: photo,
                ),
                // Vertically centered text column.
                Positioned(
                  top: 0,
                  bottom: 0,
                  left: photoOnLeft ? (effectivePhotoWidth + 20) : 20,
                  right: photoOnLeft ? 20 : (effectivePhotoWidth + 20),
                  child: Center(child: content),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// The photo content for a memory card's photo slot: the memory's own
/// bundled asset when one is wired in ([assetPath], from MemoryItem.image),
/// the soft gradient placeholder when it isn't. The full-screen preview
/// lays the same asset out with [BoxFit.contain] instead (no crop).
///
/// A missing asset must never take the layout down with it: the default
/// load-failure widget is an unwrapped error string that overflows this
/// fixed-size slot (the "RIGHT OVERFLOWED BY 104 PIXELS" seen when the
/// Best Pictures folder wasn't bundled), so load failures fall back to
/// the placeholder.
class _MemoryPhoto extends StatelessWidget {
  final String? assetPath;
  final double width;
  final double height;
  final BorderRadius borderRadius;

  const _MemoryPhoto({
    required this.assetPath,
    required this.width,
    required this.height,
    required this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final path = assetPath;
    if (path == null) {
      return _PhotoPlaceholder(
        width: width,
        height: height,
        borderRadius: borderRadius,
      );
    }
    // With BoxFit.cover in a tall portrait slot, constraining only the narrower
    // axis (width) under-decodes landscape and 3:4 photos along the tall axis,
    // forcing BoxFit.cover to upscale them 2-3x (blurry). Constraining the
    // longer axis keeps every photo crisp at 1:1 physical pixels without
    // decoding full camera-resolution bitmaps.
    final decodeByHeight = height >= width;
    return ClipRRect(
      borderRadius: borderRadius,
      child: Image.asset(
        path,
        width: width,
        height: height,
        cacheWidth: decodeByHeight ? null : ImageDecode.width(width, context),
        cacheHeight: decodeByHeight ? ImageDecode.height(height, context) : null,
        gaplessPlayback: true,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
        errorBuilder: (context, error, stackTrace) => _PhotoPlaceholder(
          width: width,
          height: height,
          borderRadius: borderRadius,
        ),
      ),
    );
  }
}

/// Placeholder for a memory's photo — a soft rose/gold gradient block with
/// an image icon, standing in until real photos are wired in. Used directly
/// by [_MemoryPhoto], which wraps the wired-in assets and falls back to
/// this placeholder when an asset is missing. The sizing, clipping, and
/// alternating placement in MemoryCard stay the same.
class _PhotoPlaceholder extends StatelessWidget {
  final double width;
  final double height;
  final BorderRadius borderRadius;
  final double iconSize;

  const _PhotoPlaceholder({
    required this.width,
    required this.height,
    required this.borderRadius,
    this.iconSize = 36,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.rose.withValues(alpha: 0.45),
              AppColors.gold.withValues(alpha: 0.45),
            ],
          ),
        ),
        alignment: Alignment.center,
        child: Icon(
          Icons.image_outlined,
          size: iconSize,
          color: AppColors.paper.withValues(alpha: 0.85),
        ),
      ),
    );
  }
}

/// Opens a full-screen preview of a memory's photo. This is intentionally
/// separate from the card's own onTap (which opens the gallery tab) — the
/// photo has its own destination, not the gallery.
void _openMemoryPhotoPreview(
  BuildContext context, {
  required MemoryItem memory,
}) {
  Navigator.of(context).push(
    overlayRoute(
      _MemoryPhotoPreview(memory: memory),
      barrierColor: AppColors.viewerBackground.withValues(alpha: 0.88),
      barrierDismissible: true,
    ),
  );
}

/// Full-screen photo viewer. Tap anywhere, or the close button, to dismiss.
///
/// The photo keeps its own aspect ratio inside the screen: the destination
/// used to be a square with [BoxFit.cover], which cut portrait photos off
/// at the top/bottom (and landscape ones at the sides). It now fits the
/// whole photo inside the available box with [BoxFit.contain].
class _MemoryPhotoPreview extends StatelessWidget {
  final MemoryItem memory;
  const _MemoryPhotoPreview({required this.memory});

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    // Leave room for the close button and breathing space around the photo.
    final maxWidth = screen.width * 0.92;
    final maxHeight = screen.height * 0.78;
    final path = memory.image;

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context).pop(),
      },
      child: Focus(
        autofocus: true,
        child: GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: SafeArea(
              child: Stack(
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: maxWidth,
                        maxHeight: maxHeight,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: path == null
                            ? _PhotoPlaceholder(
                                width: maxWidth,
                                height: maxWidth,
                                borderRadius: BorderRadius.circular(12),
                                iconSize: 64,
                              )
                            : Image.asset(
                                path,
                                fit: BoxFit.contain,
                                filterQuality: FilterQuality.high,
                                errorBuilder: (context, error, stackTrace) =>
                                    _PhotoPlaceholder(
                                      width: maxWidth,
                                      height: maxWidth,
                                      borderRadius: BorderRadius.circular(12),
                                      iconSize: 64,
                                    ),
                              ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: IconButton(
                      tooltip: 'Close (Esc)',
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.linen,
                        size: 28,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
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
}

// ---------------------------------------------------------------------
// Shared micro-interaction widgets, private to this file.
// ---------------------------------------------------------------------

// -- Quote card (story section) --
/// Serif quote card with a large opening quotation mark, an ornament
/// divider, and an attribution in the homepage content voice.
class QuoteCard extends StatelessWidget {
  final String quote, attribution;
  const QuoteCard({super.key, required this.quote, required this.attribution});

  static const Color _badgeGreen = Color(0xFF47583C);
  static const double _badgeSize = 40.0;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: _badgeSize / 2),
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.paper,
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
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 18),
            child: Column(
              children: [
                Text(
                  quote,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    height: 1.45,
                    color: AppColors.warmDark,
                  ),
                ),
                const SizedBox(height: 10),
                const OrnamentDivider(
                  lineLength: 24,
                  lineAlpha: 0.35,
                  gap: 8,
                  center: OrnamentCenter.dot,
                ),
                const SizedBox(height: 8),
                Text(
                  attribution,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: AppColors.warmDark,
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          top: 0,
          child: Container(
            width: _badgeSize,
            height: _badgeSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.paper,
              boxShadow: [
                BoxShadow(
                  color: AppColors.warmDark.withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
                BoxShadow(
                  color: AppColors.warmDark.withValues(alpha: 0.04),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                '\u201C',
                style: TextStyle(
                  fontFamily: 'PlayfairDisplay',
                  fontFamilyFallback: ['Times New Roman', 'serif'],
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: _badgeGreen,
                  height: 0.85,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// -- Timeline (story section) --
/// Vertical timeline of life events: year rail with dot markers
/// and the event title + description.
class TimelineWidget extends StatelessWidget {
  final List<LifeEvent> events;
  const TimelineWidget({super.key, required this.events});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    return Column(
      children: List.generate(events.length, (i) {
        final e = events[i];
        final isLast = i == events.length - 1;

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 48,
                child: Column(
                  children: [
                    Text(
                      e.year,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.warmDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Crisp bullseye ring marker (outer hairline ring + dark sage core).
                    Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.cream,
                        border: Border.all(
                          color: AppColors.warmBorder,
                          width: 1.2,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Container(
                        width: 5.5,
                        height: 5.5,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.sage,
                        ),
                      ),
                    ),
                    if (!isLast)
                      Expanded(
                        child: Container(
                          width: 1,
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          color: AppColors.warmBorder.withValues(alpha: 0.65),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(bottom: isLast ? 0 : 24, top: 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lang.t(e.titleKey),
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.warmDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        lang.t(e.descriptionKey),
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13.5,
                          fontWeight: FontWeight.w400,
                          color: AppColors.warmDark,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
