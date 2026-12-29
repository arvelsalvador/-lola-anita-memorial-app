import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nita/core/constants/app_constants.dart';
import 'package:nita/core/ui/responsive.dart';
import 'package:nita/core/utils/image_decode.dart';
import 'package:nita/core/localization/language_provider.dart';
import 'package:nita/core/utils/display_utils.dart';
import 'package:nita/core/utils/motion.dart';
import 'package:nita/core/utils/navigation.dart';
import 'package:nita/controllers/words_controller.dart';
import 'package:nita/controllers/guide_controller.dart';
import 'package:nita/data/guide/guide_repository.dart';
import 'package:nita/models/words_model.dart';
import 'package:nita/views/guide/guide_page.dart';
import 'package:nita/widgets/gradient_avatar.dart';
import 'package:nita/widgets/pressable_scale.dart';
import 'package:nita/widgets/reveal_on_appear.dart';

/// Words tab — the family's words for Lola Anita, redesigned to match the
/// new mockup: a serif title + italic subtitle, filter chips (Lahat /
/// Mga anak / Mga apo / Mga kapamilya), a pinned "Pinakaminamahal na
/// alaala" featured card, and one card per member with photo, name,
/// relation, quote, and a "Naiwan noong …" date footer.
/// Quote data comes from [WordsController.data] (featuredQuote +
/// familyQuotes), which is shared with (but untouched by) the condolences
/// candle feature.
class WordsPage extends StatefulWidget {
  final ScrollController? controller;

  /// Reports the active tab index from the home shell, so the guide knows
  /// when the Words tab (3) is actually open.
  final ValueNotifier<int>? activeTab;

  /// Bumped by the shell's top-bar `?` to replay the Words guide.
  final ValueListenable<int>? guideRequests;

  /// Created by the home shell (composition root) and injected here — the
  /// view never constructs or owns the controller.
  final WordsController wordsController;

  const WordsPage({
    super.key,
    this.controller,
    this.activeTab,
    this.guideRequests,
    required this.wordsController,
  });

  @override
  State<WordsPage> createState() => _WordsPageState();
}

class _WordsPageState extends State<WordsPage> {
  static const int _wordsTab = 3;

  QuoteGroup? _filter; // null = Lahat

  /// Marks the filter-pills row, the guide's lit target.
  final GlobalKey _filterPillsKey = GlobalKey();

  /// Published to the guide so the hole stays glued to the filter pills row.
  final ValueNotifier<Rect?> _filterPillsRect = ValueNotifier<Rect?>(null);

  /// One-shot guard so the guide is scheduled at most once per page instance.
  bool _guideCheckStarted = false;

  /// True while the guide route is on screen.
  bool _guideOpen = false;

  @override
  void initState() {
    super.initState();
    widget.guideRequests?.addListener(_onGuideRequested);
  }

  @override
  void didUpdateWidget(covariant WordsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.guideRequests, widget.guideRequests)) {
      oldWidget.guideRequests?.removeListener(_onGuideRequested);
      widget.guideRequests?.addListener(_onGuideRequested);
    }
  }

  @override
  void dispose() {
    widget.guideRequests?.removeListener(_onGuideRequested);
    _filterPillsRect.dispose();
    super.dispose();
  }

  void _onGuideRequested() => _maybeShowWordsGuide(replay: true);

  void _maybeShowWordsGuide({bool replay = false}) {
    if (_guideOpen) return;
    if (!replay && _guideCheckStarted) return;
    if (widget.activeTab?.value != _wordsTab) return;
    _guideCheckStarted = true;

    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _openWordsGuide(replay: replay),
    );
    WidgetsBinding.instance.scheduleFrame();
  }

  Future<void> _openWordsGuide({bool replay = false}) async {
    if (!mounted || _guideOpen || widget.activeTab?.value != _wordsTab) {
      return;
    }

    if (!replay) {
      final seen = await const GuideRepository.words().hasSeen();
      if (!mounted || seen || widget.activeTab?.value != _wordsTab) return;
    }

    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) {
      if (!replay) _guideCheckStarted = false;
      return;
    }

    // HomeShell resets the new tab's scroll offset and fades in on the frame
    // after activeTab changes; wait for that frame so the scroll reset has
    // already landed before measuring the filter pills row.
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || _guideOpen || widget.activeTab?.value != _wordsTab) {
      return;
    }

    final scrollController = widget.controller;
    if (scrollController != null &&
        scrollController.hasClients &&
        scrollController.position.pixels > 0) {
      scrollController.jumpTo(0);
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted || _guideOpen || widget.activeTab?.value != _wordsTab) {
        return;
      }
    }

    // Retry for a few frames if the pills row isn't laid out or on-screen yet.
    var rect = _pillsRectOnScreen();
    for (var i = 0; i < 6 && rect == null; i++) {
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted || _guideOpen || widget.activeTab?.value != _wordsTab) {
        return;
      }
      rect = _pillsRectOnScreen();
    }
    _filterPillsRect.value = rect;

    _guideOpen = true;
    Navigator.of(context)
        .push(
          fadeRoute(
            GuidePage(
              tour: GuideTour.words,
              wordsFilterPillsRect: _filterPillsRect,
            ),
            opaque: false,
          ),
        )
        .then((_) {
          if (!mounted) return;
          _guideOpen = false;
        });
    _refreshPillsRect(attempts: 6);
  }

  void _refreshPillsRect({int attempts = 0}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_guideOpen) return;
      final rect = _pillsRectOnScreen();
      if (rect != _filterPillsRect.value) _filterPillsRect.value = rect;
      if (attempts > 0) {
        _refreshPillsRect(attempts: attempts - 1);
      }
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  Rect? _pillsRectOnScreen() {
    final box =
        _filterPillsKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    final topLeft = box.localToGlobal(Offset.zero);
    final rect = topLeft & box.size;
    final screen = Offset.zero & MediaQuery.sizeOf(context);
    if (rect.top < 0 || rect.bottom > screen.height) return null;
    // Trim the vertical shadow headroom (top: 2, bottom: 12) inside
    // _FilterChips so the spotlight outline hugs the 36px chips evenly.
    return Rect.fromLTRB(
      rect.left - 10,
      rect.top + 2 - 5,
      rect.right + 10,
      rect.bottom - 12 + 5,
    );
  }

  @override
  Widget build(BuildContext context) {
    const data = WordsController.data;
    final lang = context.watch<LanguageProvider>();
    final locked = context.watch<GuideController?>()?.inputLocked ?? false;

    final quotes = _filter == null
        ? data.familyQuotes
        : data.familyQuotes
              .where((q) => q.group == _filter)
              .toList(growable: false);

    final isDesktop = Responsive.isDesktop(context);
    final hPad = isDesktop ? 32.0 : 18.0;

    Widget quoteCard(int index) => RevealOnAppear(
      key: ValueKey(quotes[index].quoteKey),
      id: 'words-quote-${quotes[index].quoteKey}',
      index: 3 + index,
      floatUp: true,
      animate: index < 6,
      child: FamilyQuoteCard(quote: quotes[index]),
    );

    return CustomScrollView(
      controller: widget.controller,
      primary: false,
      cacheExtent: 500,
      physics: locked ? const NeverScrollableScrollPhysics() : null,
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(hPad, isDesktop ? 24 : 16, hPad, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // ── Centered bold Inter title + subtitle ──────────────
                RevealOnAppear(
                  id: 'words-header',
                  index: 0,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          lang.t('nav_words'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            height: 1.1,
                            letterSpacing: -0.4,
                            color: AppColors.warmDark,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        lang.t('words_subtitle'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13.5,
                          fontWeight: FontWeight.w400,
                          height: 1.35,
                          color: AppColors.warmDark,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                // ── Filter chips ───────────────────────────────────────
                RevealOnAppear(
                  id: 'words-filter-pills',
                  index: 1,
                  child: Center(
                    child: KeyedSubtree(
                      key: _filterPillsKey,
                      child: _FilterChips(
                        active: _filter,
                        onSelected: (group) => setState(() => _filter = group),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: isDesktop ? 22 : 16),
              ],
            ),
          ),
        ),
        if (_filter == null)
          SliverPadding(
            padding: EdgeInsets.fromLTRB(hPad, 0, hPad, isDesktop ? 22 : 14),
            sliver: SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isDesktop ? 820 : double.infinity,
                  ),
                  child: RevealOnAppear(
                    id: 'words-featured',
                    index: 2,
                    floatUp: true,
                    child: _FeaturedQuoteCard(quote: data.featuredQuote),
                  ),
                ),
              ),
            ),
          ),
        if (quotes.isEmpty)
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              hPad,
              0,
              hPad,
              Responsive.bottomNavClearance(context),
            ),
            sliver: SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  lang.t('words_empty'),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.homeContent.copyWith(
                    color: AppColors.warmDark,
                  ),
                ),
              ),
            ),
          )
        else if (isDesktop)
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              hPad,
              0,
              hPad,
              Responsive.bottomNavClearance(context),
            ),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate((context, rowIndex) {
                final firstIndex = rowIndex * 2;
                final secondIndex = firstIndex + 1;
                final rowCount = (quotes.length + 1) ~/ 2;
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: rowIndex + 1 < rowCount ? 24 : 0,
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final cardWidth = (constraints.maxWidth - 24) / 2;
                      if (secondIndex >= quotes.length) {
                        return Center(
                          child: SizedBox(
                            width: cardWidth,
                            child: quoteCard(firstIndex),
                          ),
                        );
                      }
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: quoteCard(firstIndex)),
                          const SizedBox(width: 24),
                          Expanded(child: quoteCard(secondIndex)),
                        ],
                      );
                    },
                  ),
                );
              }, childCount: (quotes.length + 1) ~/ 2),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 132),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) => Padding(
                  key: ValueKey(quotes[i].quoteKey),
                  padding: const EdgeInsets.only(bottom: 12),
                  child: RevealOnAppear(
                    id: 'words-quote-${quotes[i].quoteKey}',
                    index: 3 + i,
                    floatUp: true,
                    animate: i < 6,
                    child: FamilyQuoteCard(quote: quotes[i]),
                  ),
                ),
                childCount: quotes.length,
              ),
            ),
          ),
      ],
    );
  }
}

/// The horizontal "Lahat / Mga anak / Mga apo / Mga kapamilya" chip row.
/// Tapping the active chip again returns to "Lahat".
class _FilterChips extends StatelessWidget {
  final QuoteGroup? active;
  final ValueChanged<QuoteGroup?> onSelected;

  const _FilterChips({required this.active, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();

    Widget chip({
      required String label,
      required bool selected,
      VoidCallback? onTap,
    }) {
      return _FilterChip(label: label, selected: selected, onTap: onTap);
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      padding: const EdgeInsets.only(top: 2, bottom: 12),
      child: Row(
        children: [
          chip(
            label: lang.t('words_filter_all'),
            selected: active == null,
            onTap: active == null ? null : () => onSelected(null),
          ),
          const SizedBox(width: 8),
          chip(
            label: lang.t('words_filter_children'),
            selected: active == QuoteGroup.children,
            onTap: () => onSelected(
              active == QuoteGroup.children ? null : QuoteGroup.children,
            ),
          ),
          const SizedBox(width: 8),
          chip(
            label: lang.t('words_filter_grandchildren'),
            selected: active == QuoteGroup.grandchildren,
            onTap: () => onSelected(
              active == QuoteGroup.grandchildren
                  ? null
                  : QuoteGroup.grandchildren,
            ),
          ),
          const SizedBox(width: 8),
          chip(
            label: lang.t('words_filter_siblings'),
            selected: active == QuoteGroup.siblings,
            onTap: () => onSelected(
              active == QuoteGroup.siblings ? null : QuoteGroup.siblings,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  const _FilterChip({required this.label, required this.selected, this.onTap});

  @override
  Widget build(BuildContext context) {
    const activeFill = AppColors.botanicalGreen;
    const activeText = AppColors.linen;
    const unselectedBg = AppColors.paper;
    const unselectedText = AppColors.warmDark;
    final pillRadius = BorderRadius.circular(12);

    return HoverBuilder(
      enabled: onTap != null,
      builder: (context, hovered) => PressableScale(
        enabled: onTap != null,
        child: Material(
          color: Colors.transparent,
          borderRadius: pillRadius,
          child: InkWell(
            borderRadius: pillRadius,
            mouseCursor: onTap != null
                ? SystemMouseCursors.click
                : SystemMouseCursors.basic,
            onTap: onTap,
            child: AnimatedContainer(
              duration: AppMotion.fast,
              curve: AppMotion.easeOut,
              constraints: const BoxConstraints(minHeight: 36),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: selected
                    ? activeFill
                    : (hovered ? AppColors.fieldFill : unselectedBg),
                borderRadius: pillRadius,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.warmDark.withValues(
                      alpha: hovered ? 0.12 : 0.08,
                    ),
                    blurRadius: hovered ? 20 : 14,
                    spreadRadius: -2,
                    offset: Offset(0, hovered ? 8 : 6),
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
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
                  height: 1.2,
                  color: selected ? activeText : unselectedText,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The pinned "Pinakaminamahal na alaala" card — warm golden-parchment fill,
/// subtle tan border, centered label, italic PlayfairDisplay quote, and
/// centered attribution.
class _FeaturedQuoteCard extends StatelessWidget {
  final FamilyQuote quote;

  const _FeaturedQuoteCard({required this.quote});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final isDesktop = Responsive.isDesktop(context);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.warmDark.withValues(alpha: 0.07),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            left: 14,
            top: 4,
            child: IgnorePointer(
              child: Text(
                '\u201C',
                style: TextStyle(
                  fontFamily: 'PlayfairDisplay',
                  fontFamilyFallback: const ['Times New Roman', 'serif'],
                  fontSize: 78,
                  height: 1.0,
                  color: const Color(0xFFE7DFD2).withValues(alpha: 0.55),
                ),
              ),
            ),
          ),
          Positioned(
            right: 14,
            bottom: -18,
            child: IgnorePointer(
              child: Text(
                '\u201D',
                style: TextStyle(
                  fontFamily: 'PlayfairDisplay',
                  fontFamilyFallback: const ['Times New Roman', 'serif'],
                  fontSize: 78,
                  height: 1.0,
                  color: const Color(0xFFE7DFD2).withValues(alpha: 0.55),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 36 : 24,
              vertical: isDesktop ? 26 : 22,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  lang.t('words_featured_label').toUpperCase(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.9,
                    color: AppColors.warmDark,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '\u201C${lang.t(quote.quoteKey)}\u201D',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'PlayfairDisplay',
                    fontFamilyFallback: const ['Times New Roman', 'serif'],
                    fontStyle: FontStyle.italic,
                    fontSize: isDesktop ? 18 : 16.5,
                    height: 1.45,
                    color: AppColors.warmDark,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  lang.t(quote.nameKey),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w400,
                    color: AppColors.warmDark,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One member quote card: circular photo avatar, italic serif quote,
/// bold name + warm sienna relation, and right-aligned date footer inside
/// our unified warm-ivory outlined card.
class FamilyQuoteCard extends StatelessWidget {
  final FamilyQuote quote;
  const FamilyQuoteCard({super.key, required this.quote});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    return RepaintBoundary(
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.paper,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.warmDark.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _MemberAvatar(
                photoPath: quote.photoPath,
                name: lang.t(quote.nameKey),
                size: 52,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '\u201C${lang.t(quote.quoteKey)}\u201D',
                      style: const TextStyle(
                        fontFamily: 'PlayfairDisplay',
                        fontFamilyFallback: ['Times New Roman', 'serif'],
                        fontSize: 16.5,
                        height: 1.4,
                        color: AppColors.warmDark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          lang.t(quote.nameKey),
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.warmDark,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAE3D7),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            lang.t(quote.relationKey),
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 11.5,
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
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Flexible(
                child: Text(
                  lang.t(quote.dateKey),
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    color: AppColors.warmDark,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
    );
  }
}

/// Circular member photo with a gold ring; falls back to a gradient
/// initials avatar when [photoPath] is null.
class _MemberAvatar extends StatelessWidget {
  final String? photoPath;
  final String name;
  final double size;

  const _MemberAvatar({
    required this.photoPath,
    required this.name,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    final path = photoPath;
    if (path == null || path.isEmpty) {
      return GradientAvatar(size: size, initials: _initialsOf(name));
    }
    // ClipOval + Image.asset (with errorBuilder) instead of
    // DecorationImage — a missing bundled photo falls back to initials
    // instead of throwing a red-screen paint error.
    return SizedBox(
      width: size,
      height: size,
      child: ClipOval(
        child: Image.asset(
          path,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          filterQuality: FilterQuality.medium,
          cacheWidth: ImageDecode.width(size, context),
          errorBuilder: (_, _, _) =>
              GradientAvatar(size: size, initials: _initialsOf(name)),
        ),
      ),
    );
  }

  static String _initialsOf(String name) {
    return DisplayUtils.initialsOf(name).toUpperCase();
  }
}
