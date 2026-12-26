part of 'home_page.dart';

/// The memorial hero: full-bleed background photo with a warm scrim, the
/// arched "In Loving Memory" header, the framed oval portrait, her name,
/// years, tagline, and a divider ornament.
class LolaHeroHeader extends StatelessWidget {
  const LolaHeroHeader({super.key, required this.model, this.onTap});

  final HomeModel model;
  final VoidCallback? onTap;

  static const _backgroundAsset =
      'assets/images/editing_images/memorial_header_background_raw.jpg';
  static const _maxContentWidth = 720.0;
  static const _sidePad = 18.0;
  // Top spacing inside the hero (the brand bar above it handles the status
  // bar, so this is just a small breathing gap).
  static const _topPad = 26.0;
  // "In Loving Memory" header above the portrait, styled after the memorial
  // reference graphic: uppercase serif, generous letter-spacing, pale gold,
  // arcing along the top of the portrait's circle. The block is tall because
  // the curved text dips down at its ends.
  static const _memorialBlock = 38.0;
  static const _gapMemorial = 12.0;
  static const _gapPhoto = 16.0;
  static const _nameBlock = 50.0;
  static const _gapName = 6.0;
  static const _yearsBlock = 28.0;
  static const _gapYears = 10.0;
  static const _taglineBlock = 44.0;
  static const _gapTaglineDivider = 14.0;
  static const _dividerBlock = 8.0;

  // Fallback fonts kick in on platforms (Android/Web) where 'Georgia'
  // isn't registered as an asset font, so text never silently disappears.
  static const _serifFallback = ['Times New Roman', 'serif'];

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final isDesktop = Responsive.isDesktop(context);

    return Container(
      color: AppColors.warmDark,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final screen = MediaQuery.sizeOf(context);
          final wideBackdrop =
              screen.height > 0 && (screen.width / screen.height) > (16 / 9);

          final backdrop = Image.asset(
            _backgroundAsset,
            fit: BoxFit.cover,
            filterQuality: FilterQuality.high,
            // Decode on the cover-limiting axis so both portrait phones and
            // widescreen desktop monitors get crisp hero artwork.
            cacheWidth: wideBackdrop
                ? ImageDecode.width(screen.width, context)
                : null,
            cacheHeight: wideBackdrop
                ? null
                : ImageDecode.height(screen.height, context),
            errorBuilder: (context, error, stackTrace) =>
                const SizedBox.shrink(),
          );

          final scrim = DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                // Alpha bytes preserved exactly (0x4D / 0x8C / 0xE6).
                colors: [
                  AppColors.heroScrim.withValues(
                    alpha: 77 / 255,
                  ), // ~30% at top
                  AppColors.warmDark.withValues(
                    alpha: 140 / 255,
                  ), // ~55% mid
                  AppColors.heroScrim.withValues(
                    alpha: 230 / 255,
                  ), // ~90% bottom
                ],
              ),
            ),
          );

          if (isDesktop && constraints.maxWidth >= 960) {
            return _buildDesktopHero(
              context,
              lang: lang,
              constraints: constraints,
              backdrop: backdrop,
              scrim: scrim,
            );
          }

          final narrow = constraints.maxWidth < 380;
          final taglineFont = narrow ? 14.0 : 16.0;
          final nameFont = narrow ? 36.0 : 42.0;

          const statusTop = _topPad;
          const fixed =
              _memorialBlock +
              _gapMemorial +
              _gapPhoto +
              _nameBlock +
              _gapName +
              _yearsBlock +
              _gapYears +
              _taglineBlock +
              _gapTaglineDivider +
              _dividerBlock;
          // The width the content column is allowed to take; the portrait
          // must fit inside it or the FittedBox would shrink the whole hero.
          final contentWidth = (constraints.maxWidth - 2 * _sidePad).clamp(
            0.0,
            _maxContentWidth - 2 * _sidePad,
          );
          // The border art is square and wider than the framed photo
          // opening, so the portrait is capped by whichever budget runs out
          // first: the height left after the text blocks, or the width.
          final byHeight =
              (constraints.maxHeight - statusTop - fixed) /
              FramedMemorialPortrait.frameHeightScale;
          final byWidth = contentWidth / FramedMemorialPortrait.frameScale;
          final circleSize = (byHeight < byWidth ? byHeight : byWidth).clamp(
            64.0,
            150.0,
          );

          return Stack(
            fit: StackFit.expand,
            children: [
              backdrop,
              scrim,
              Align(
                alignment: Alignment.center,
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.25,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.topCenter,
                    child: SizedBox(
                      width: contentWidth,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(height: statusTop),
                          _memorialHeader(lang.t('tribute_in_loving_memory')),
                          const SizedBox(height: _gapMemorial),
                          Semantics(
                            label: lang.t('hero_portrait_label', {
                              'name': model.name,
                            }),
                            image: true,
                            child: _Pressable(
                              borderRadius: BorderRadius.circular(
                                circleSize *
                                    FramedMemorialPortrait.frameHeightScale /
                                    2,
                              ),
                              onTap: onTap,
                              child: FramedMemorialPortrait(size: circleSize),
                            ),
                          ),
                          const SizedBox(height: _gapPhoto),
                          _name(nameFont),
                          const SizedBox(height: _gapName),
                          Semantics(
                            label: lang.t('hero_years_label', {
                              'birth': '${model.birthYear}',
                              'passing': '${model.passingYear}',
                            }),
                            child: Text(
                              '${model.birthYear} • ${model.passingYear}',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: _serifFallback,
                                fontSize: 18,
                                letterSpacing: 2,
                                color: const Color(
                                  0xFFF0E4C8,
                                ).withValues(alpha: 0.9),
                              ),
                            ),
                          ),
                          const SizedBox(height: _gapYears),
                          SizedBox(
                            height: _taglineBlock,
                            child: Text(
                              // Localized tagline — add 'hero_tagline' to each
                              // language map (english/tagalog/bicol) so this
                              // switches along with the EN/TL/BC toggle.
                              lang.t('hero_tagline'),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: _serifFallback,
                                fontSize: taglineFont,
                                color: AppColors.paleGold,
                              ),
                            ),
                          ),
                          const SizedBox(height: _gapTaglineDivider),
                          // Thin divider line with a centered gold diamond,
                          // flush at the bottom edge of the hero so it sits
                          // exactly on the seam between the dark header and
                          // the cream body, matching the design reference.
                          const OrnamentDivider(lineAlpha: 0.45),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Desktop widescreen hero: places the arched header + framed portrait on
  /// the left and her name, years, divider, tagline, and gallery cue on the
  /// right so the banner balances wide viewports and keeps Story content
  /// visible above the fold.
  Widget _buildDesktopHero(
    BuildContext context, {
    required LanguageProvider lang,
    required BoxConstraints constraints,
    required Widget backdrop,
    required Widget scrim,
  }) {
    final availableHeight = constraints.maxHeight;
    final portraitBudget =
        ((availableHeight - 86) / FramedMemorialPortrait.frameHeightScale)
            .clamp(92.0, 160.0);

    return Stack(
      fit: StackFit.expand,
      children: [
        backdrop,
        scrim,
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1020),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: 940,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _memorialHeader(lang.t('tribute_in_loving_memory')),
                          const SizedBox(height: 8),
                          Semantics(
                            label: lang.t('hero_portrait_label', {
                              'name': model.name,
                            }),
                            image: true,
                            child: _Pressable(
                              borderRadius: BorderRadius.circular(
                                portraitBudget *
                                    FramedMemorialPortrait.frameHeightScale /
                                    2,
                              ),
                              onTap: onTap,
                              child: FramedMemorialPortrait(
                                size: portraitBudget,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 56),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Semantics(
                              header: true,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  model.name,
                                  style: const TextStyle(
                                    fontFamily: 'PlayfairDisplay',
                                    fontFamilyFallback: _serifFallback,
                                    fontSize: 48,
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.cream,
                                    height: 1.1,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Semantics(
                              label: lang.t('hero_years_label', {
                                'birth': '${model.birthYear}',
                                'passing': '${model.passingYear}',
                              }),
                              child: Text(
                                '${model.birthYear}  •  ${model.passingYear}',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontFamilyFallback: _serifFallback,
                                  fontSize: 18,
                                  letterSpacing: 3,
                                  color: AppColors.goldLight.withValues(
                                    alpha: 0.92,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            const Row(
                              children: [
                                OrnamentDivider(
                                  lineLength: 72,
                                  lineAlpha: 0.5,
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              lang.t('hero_tagline'),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'PlayfairDisplay',
                                fontFamilyFallback: _serifFallback,
                                fontStyle: FontStyle.italic,
                                fontSize: 18,
                                height: 1.5,
                                color: AppColors.paleGold,
                              ),
                            ),
                            if (onTap != null) ...[
                              const SizedBox(height: 20),
                              HoverBuilder(
                                builder: (context, hovered) => Material(
                                  color: Colors.transparent,
                                  borderRadius: BorderRadius.circular(99),
                                  clipBehavior: Clip.antiAlias,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(99),
                                    mouseCursor: SystemMouseCursors.click,
                                    onTap: onTap,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 18,
                                        vertical: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        color: hovered
                                            ? AppColors.gold.withValues(
                                                alpha: 0.22,
                                              )
                                            : Colors.white.withValues(
                                                alpha: 0.08,
                                              ),
                                        borderRadius: BorderRadius.circular(99),
                                        border: Border.all(
                                          color: AppColors.gold.withValues(
                                            alpha: hovered ? 0.7 : 0.42,
                                          ),
                                          width: 0.9,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.photo_library_outlined,
                                            size: 16,
                                            color: AppColors.goldLight,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            lang.t('nav_gallery'),
                                            style: const TextStyle(
                                              fontFamily: 'Inter',
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.goldLight,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          const Icon(
                                            Icons.arrow_forward_rounded,
                                            size: 15,
                                            color: AppColors.gold,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: OrnamentDivider(lineAlpha: 0.38),
        ),
      ],
    );
  }

  Widget _memorialHeader(String text) {
    return CurvedMemorialHeader(text: text);
  }

  Widget _name(double fontSize) {
    return Semantics(
      header: true,
      child: SizedBox(
        height: _nameBlock,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            model.name,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Inter',
              fontFamilyFallback: _serifFallback,
              fontSize: fontSize,
              fontWeight: FontWeight.w400,
              color: AppColors.cream,
              height: 1.1,
            ),
          ),
        ),
      ),
    );
  }
}
