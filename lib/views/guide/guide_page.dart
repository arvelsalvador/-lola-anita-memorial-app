import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:nita/controllers/guide_controller.dart';
import 'package:nita/core/constants/app_constants.dart';
import 'package:nita/core/localization/language_provider.dart';
import 'package:nita/core/utils/guide_art_precache.dart';
import 'package:nita/data/guide/guide_repository.dart';
import 'package:nita/data/visitors/visitor_repository.dart';
import 'package:nita/views/guide/guide_content.dart';
import 'package:nita/widgets/abuloy_touch.dart';
import 'package:nita/widgets/app_bottom_nav.dart';
import 'package:nita/widgets/app_brand_bar.dart';
import 'package:nita/widgets/top_bar_icons.dart';

/// Which tour a [GuidePage] runs.
enum GuideTour {
  /// Homepage: top bar, Abuloy touch, bottom navigation.
  home,

  /// Gallery: the search bar, then the filter pills.
  gallery,

  /// Family: a single hint pointing at a member card.
  family,

  /// Words (Mga Salita): a single hint pointing at the filter pills.
  words,

  /// Condolences (Pakikiramay): private message, community stories, and reply/react.
  condolences,
}

/// First-visit "spotlight" guide: the app is dimmed, one real part stays lit,
/// and Nanay explains it in a speech bubble.
///
/// Homepage tour (three stops):
///   1. Top bar — language switch and Settings.
///   2. Abuloy touch — the floating gift button.
///   3. Bottom nav — the five tabs.
///
/// Gallery tour (three stops):
///   1. The search bar — type to narrow the photo grid.
///   2. The filter pills — categories plus the candle-gated Huling Araw row.
///   3. The featured card — tap to play the photos as a slideshow with music.
///
/// Family tour (one stop):
///   1. A member card — tap any card to read that person's details.
///
/// The real controls stay lit through a cut-out in the scrim.
///
/// Shown once automatically (see `HomePage` and `GalleryGridView`), and the
/// homepage tour is always reachable again from the top-bar `?` and Settings.
/// Closing it by any route — the last button, Skip, or the system back
/// gesture — marks that tour seen, so it never nags twice.
///
/// Accessibility: large type, 56px buttons with visible labels, high contrast
/// against the scrim, no autoplay or timers, and the lit app fragments are
/// hidden from screen readers because the bubble already names them.
class GuidePage extends StatefulWidget {
  /// Which tour to show. Defaults to the homepage tour so existing callers
  /// (Settings, the top-bar `?`) keep working unchanged.
  final GuideTour tour;

  /// Global rect of the Gallery search bar, lit by the first Gallery stop.
  final Rect? searchBarRect;

  /// Global rect of the Gallery filter-pill row, lit by the second stop.
  final Rect? filterPillsRect;

  /// Called when the filter-pills stop becomes visible, so the Gallery can
  /// scroll the row to the gold Huling Araw pill. Optional: the direct-widget
  /// tests and any future non-Gallery use can omit it.
  final VoidCallback? onFilterPillsShown;

  /// Global rect of the gold Huling Araw pill, published by the Gallery once
  /// its row has finished sliding. The pills stop rings it inside the lit row
  /// so the copy's "this gold pill" has something to point at.
  final ValueListenable<Rect?>? hulingArawRect;

  /// Called when the featured-slideshow stop becomes visible, so the Gallery
  /// can scroll the card on screen (short viewports) before it is lit.
  final VoidCallback? onFeaturedCardShown;

  /// Global rect of the featured slideshow card. A listenable because the
  /// Gallery may have to scroll the card into view after the stop opens; the
  /// hole follows as soon as the new position is measured.
  final ValueListenable<Rect?>? featuredCardRect;

  /// Global rect of the Family tree area for the pan/drag step.
  final ValueListenable<Rect?>? familyPanRect;

  /// Global rect of the Family member card the tour points at. A listenable
  /// because the page scrolls the card on screen before lighting it, and keeps
  /// the hole glued to it if the list moves while the guide is open.
  final ValueListenable<Rect?>? familyMemberRect;

  /// Global rect of the Family tree +/- zoom pill.
  final ValueListenable<Rect?>? familyZoomRect;

  /// Global rect of the Words filter-pill row the tour points at.
  final ValueListenable<Rect?>? wordsFilterPillsRect;

  /// Global rect of the Condolences private message area.
  final ValueListenable<Rect?>? condolencesPrivateMessageRect;

  /// Global rect of the Condolences community forum header / share button.
  final ValueListenable<Rect?>? condolencesForumHeaderRect;

  /// Global rect of the Condolences reaction and reply action row.
  final ValueListenable<Rect?>? condolencesActionsRect;

  /// Callbacks when stops become visible so CondolencesPage can scroll to them.
  final VoidCallback? onCondolencesPrivateMessageShown;
  final VoidCallback? onCondolencesForumHeaderShown;
  final VoidCallback? onCondolencesActionsShown;

  const GuidePage({
    super.key,
    this.tour = GuideTour.home,
    this.searchBarRect,
    this.filterPillsRect,
    this.onFilterPillsShown,
    this.hulingArawRect,
    this.onFeaturedCardShown,
    this.featuredCardRect,
    this.familyPanRect,
    this.familyMemberRect,
    this.familyZoomRect,
    this.wordsFilterPillsRect,
    this.condolencesPrivateMessageRect,
    this.condolencesForumHeaderRect,
    this.condolencesActionsRect,
    this.onCondolencesPrivateMessageShown,
    this.onCondolencesForumHeaderShown,
    this.onCondolencesActionsShown,
  });

  /// Which tour the shared top-bar `?` should replay while tab [tab] is
  /// active. The Gallery and Family tabs have their own tours; every other
  /// tab keeps the homepage tour, so the button always does something useful.
  static GuideTour tourForTab(int tab) => switch (tab) {
    1 => GuideTour.gallery,
    2 => GuideTour.family,
    _ => GuideTour.home,
  };

  /// The dimming layer over the app. Deliberately translucent: the visitor
  /// should still recognise Home underneath, not stare at a black screen.
  static const double scrimOpacity = 0.85;
  static const Key scrimKey = Key('guide-scrim');
  static const Key spotlightScrimKey = Key('guide-spotlight-scrim');
  static const Key gallerySearchOutlineKey = Key(
    'guide-gallery-search-outline',
  );
  static const Key galleryPillsOutlineKey = Key('guide-gallery-pills-outline');
  static const Key galleryHulingArawOutlineKey = Key(
    'guide-gallery-huling-araw-outline',
  );
  static const Key galleryFeaturedOutlineKey = Key(
    'guide-gallery-featured-outline',
  );
  static const Key familyPanOutlineKey = Key('guide-family-pan-outline');
  static const Key familyMemberOutlineKey = Key('guide-family-member-outline');
  static const Key familyZoomOutlineKey = Key('guide-family-zoom-outline');
  static const Key wordsPillsOutlineKey = Key('guide-words-pills-outline');
  static const Key condolencesPrivateMessageOutlineKey = Key(
    'guide-condolences-private-message-outline',
  );
  static const Key condolencesForumHeaderOutlineKey = Key(
    'guide-condolences-forum-header-outline',
  );
  static const Key condolencesActionsOutlineKey = Key(
    'guide-condolences-actions-outline',
  );

  @override
  State<GuidePage> createState() => _GuidePageState();
}

class _GuidePageState extends State<GuidePage> {
  /// The tour-specific flag. The Gallery, Family, and Words tips have their
  /// own keys, so a visitor who finished the homepage tour still sees them.
  GuideRepository get _repo => switch (widget.tour) {
    GuideTour.gallery => const GuideRepository.gallery(),
    GuideTour.family => const GuideRepository.family(),
    GuideTour.words => const GuideRepository.words(),
    GuideTour.condolences => const GuideRepository.condolences(),
    GuideTour.home => const GuideRepository(),
  };

  List<GuideStep> get _steps => switch (widget.tour) {
    GuideTour.gallery => galleryGuideSteps,
    GuideTour.family => familyGuideSteps,
    GuideTour.words => wordsGuideSteps,
    GuideTour.condolences => condolencesGuideSteps,
    GuideTour.home => guideSteps,
  };

  final VisitorRepository _visitorRepo = const VisitorRepository();
  GuideController? _guideController;
  bool _guideOpenScheduled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _guideController = context.read<GuideController>();
    if (!_guideOpenScheduled) {
      _guideOpenScheduled = true;
      // Do not notify provider listeners during the route's first build; that
      // would ask the provider scope to rebuild in the middle of this frame.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _finishing) return;
        _guideController?.isGuideOpen = true;
      });
      WidgetsBinding.instance.scheduleFrame();
    }
  }

  @override
  void dispose() {
    final controller = _guideController;
    if (controller != null &&
        (controller.isGuideOpen || controller.inputLocked)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.isGuideOpen = false;
        controller.unlockInput();
      });
    }
    super.dispose();
  }

  int _step = 0;

  /// Null while loading, '' when there is no stored visitor, otherwise the
  /// first name used in the top bar greeting.
  String? _firstName;

  @override
  void initState() {
    super.initState();
    // Only the homepage top-bar stop prints the visitor's greeting.
    if (widget.tour == GuideTour.home) _loadVisitorName();
  }

  Future<void> _loadVisitorName() async {
    String first = '';
    try {
      final full = await _visitorRepo.localName();
      first = VisitorRepository.firstName(full);
    } catch (_) {
      // Prefs unreadable — the bar falls back to the brand-only layout.
      first = '';
    }
    if (!mounted) return;
    setState(() => _firstName = first);
  }

  void _advance() {
    if (_step >= _steps.length - 1) {
      _close();
      return;
    }
    _goToStep(_step + 1);
  }

  /// Moves to [next] and lets the host page react to the new stop. Keeping
  /// this in one place means back-navigation (and future stops) triggers the
  /// same reveal as Next.
  void _goToStep(int next) {
    setState(() => _step = next);
    _notifyStepShown(next);
  }

  /// Tells the host page which stop just became visible, so it can scroll a
  /// row or reveal a card before it is lit.
  void _notifyStepShown(int index) {
    final spotlight = _steps[index].spotlight;
    switch (spotlight) {
      case GuideSpotlight.galleryFilterPills:
        widget.onFilterPillsShown?.call();
      case GuideSpotlight.galleryFeaturedCard:
        widget.onFeaturedCardShown?.call();
      case GuideSpotlight.condolencesPrivateMessage:
        widget.onCondolencesPrivateMessageShown?.call();
      case GuideSpotlight.condolencesCommunityForum:
        widget.onCondolencesForumHeaderShown?.call();
      case GuideSpotlight.condolencesReplyReact:
        widget.onCondolencesActionsShown?.call();
      default:
        break;
    }
  }

  /// True once the shared finish path has started, so a double tap cannot
  /// pop the page underneath while the guide route is fading out.
  bool _finishing = false;

  /// Maps the tour to the active shell tab id. The Words and Condolences tabs
  /// still use their original shell ids (`tribute`, `favorites`).
  String get _tabId => switch (widget.tour) {
    GuideTour.home => 'home',
    GuideTour.gallery => 'gallery',
    GuideTour.family => 'family',
    GuideTour.words => 'tribute',
    GuideTour.condolences => 'favorites',
  };

  /// One exit path for Done, Skip, system back, and an external route pop.
  ///
  /// The repository flag stays tour-scoped, while [GuideController] owns the
  /// seen state and the scroll back to the top so every tab behaves the same.
  void _finishGuide({bool closeRoute = true}) {
    if (_finishing) return;
    _finishing = true;

    _repo.markSeen();

    final controller = _guideController;
    if (controller == null) {
      if (closeRoute) _popGuideRoute();
      return;
    }

    controller.onGuideFinished(
      _tabId,
      closeOverlay: closeRoute ? _popGuideRoute : null,
    );
  }

  void _popGuideRoute() {
    if (!mounted) return;
    final navigator = Navigator.of(context);
    if (navigator.canPop()) navigator.pop();
  }

  /// Persist first, then pop. `markSeen` swallows its own errors, so this
  /// never leaves the visitor stuck on a dead button.
  void _close() => _finishGuide();

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final steps = _steps;
    final step = steps[_step];
    final isLast = _step == steps.length - 1;
    final compact = MediaQuery.sizeOf(context).width < 720;
    final stepLabel = lang.t('guide_step', {
      'current': '${_step + 1}',
      'total': '${steps.length}',
    });
    // Each tab tour has its own closing label — "Start exploring" reads
    // oddly after a couple of in-tour hints.
    final doneKey = switch (widget.tour) {
      GuideTour.gallery => 'gallery_guide_done',
      GuideTour.family => 'family_guide_done',
      GuideTour.words => 'words_guide_done',
      GuideTour.condolences => 'condolences_guide_done',
      GuideTour.home => 'guide_done',
    };

    final first = _firstName ?? '';
    final greeting = first.isNotEmpty
        ? lang.t('header_greeting', {'name': first})
        : null;

    Widget buildDialogue({
      double? maxHeight,
      double? artHeight,
      bool showArt = true,
      bool showTopConnector = false,
      bool showBottomConnector = false,
      bool alignPointerLeft = false,
    }) => _Dialogue(
      art: step.art,
      title: lang.t(step.titleKey),
      body: lang.t(step.bodyKey),
      topBarItems: _guideItemsForSpotlight(
        step.spotlight,
        lang,
        lang.t(step.bodyKey),
      ),
      nextLabel: isLast ? lang.t(doneKey) : lang.t('guide_next'),
      onNext: isLast ? _close : _advance,
      onBack: _step > 0 ? () => _goToStep(_step - 1) : null,
      skipLabel: lang.t('guide_skip'),
      onSkip: _close,
      compact: compact,
      maxHeight: maxHeight,
      artHeight: artHeight,
      showArt: showArt,
      showTopConnector: showTopConnector,
      showBottomConnector: showBottomConnector,
      alignPointerLeft: alignPointerLeft,
      stepCount: steps.length,
      activeStep: _step,
      stepLabel: stepLabel,
    );

    final Widget body;
    if (widget.tour == GuideTour.gallery) {
      final isSearch = step.spotlight == GuideSpotlight.gallerySearchBar;
      final isPills = step.spotlight == GuideSpotlight.galleryFilterPills;
      final isFeatured = step.spotlight == GuideSpotlight.galleryFeaturedCard;
      final outlineKey = isSearch
          ? GuidePage.gallerySearchOutlineKey
          : isPills
          ? GuidePage.galleryPillsOutlineKey
          : GuidePage.galleryFeaturedOutlineKey;

      // Blocks the dimmed Gallery underneath from the screen reader while the
      // bubble is talking; the lit control stays visible but inert.
      Widget cutout(Rect? rect) => BlockSemantics(
        child: _CutoutStep(
          rect: rect,
          outlineKey: outlineKey,
          holeRadius: isSearch ? 16 : (isPills ? 16 : 20),
          outlineRadius: isSearch ? 20 : (isPills ? 18 : 22),
          art: step.art,
          dialogueBuilder: buildDialogue,
          skipLabel: lang.t('guide_skip'),
          onSkip: _close,
          stepLabel: stepLabel,
          stepCount: steps.length,
          activeStep: _step,
          // The gold pill the pills copy names, ringed once the row has
          // finished sliding it into view.
          extraHighlight: isPills ? widget.hulingArawRect : null,
          extraHighlightKey: GuidePage.galleryHulingArawOutlineKey,
        ),
      );

      final featuredRect = widget.featuredCardRect;
      if (isFeatured && featuredRect != null) {
        // The card may slide into view after the stop opens, so the hole
        // follows the latest measured rect instead of the push-time one.
        body = ValueListenableBuilder<Rect?>(
          valueListenable: featuredRect,
          builder: (context, rect, _) => cutout(rect),
        );
      } else {
        body = cutout(
          isSearch
              ? widget.searchBarRect
              : isPills
              ? widget.filterPillsRect
              : null,
        );
      }
    } else if (widget.tour == GuideTour.family) {
      // Three stops: drag/pan the tree, tap a member, and zoom with +/-.
      final isPan = step.spotlight == GuideSpotlight.familyPan;
      final isZoom = step.spotlight == GuideSpotlight.familyZoom;
      final outlineKey = isPan
          ? GuidePage.familyPanOutlineKey
          : isZoom
          ? GuidePage.familyZoomOutlineKey
          : GuidePage.familyMemberOutlineKey;
      final listenable = isPan
          ? widget.familyPanRect
          : isZoom
          ? widget.familyZoomRect
          : widget.familyMemberRect;

      Widget cutout(Rect? rect) => BlockSemantics(
        child: _CutoutStep(
          rect: rect,
          outlineKey: outlineKey,
          holeRadius: isPan ? 20 : (isZoom ? 16 : 18),
          outlineRadius: isPan ? 22 : (isZoom ? 18 : 20),
          showPanHandHint: isPan,
          art: step.art,
          dialogueBuilder: buildDialogue,
          skipLabel: lang.t('guide_skip'),
          onSkip: _close,
          stepLabel: stepLabel,
          stepCount: steps.length,
          activeStep: _step,
        ),
      );

      body = listenable == null
          ? cutout(null)
          : ValueListenableBuilder<Rect?>(
              valueListenable: listenable,
              builder: (context, rect, _) => cutout(rect),
            );
    } else if (widget.tour == GuideTour.words) {
      Widget cutout(Rect? rect) => BlockSemantics(
        child: _CutoutStep(
          rect: rect,
          outlineKey: GuidePage.wordsPillsOutlineKey,
          holeRadius: 16,
          outlineRadius: 18,
          art: step.art,
          dialogueBuilder: buildDialogue,
          skipLabel: lang.t('guide_skip'),
          onSkip: _close,
          stepLabel: stepLabel,
          stepCount: steps.length,
          activeStep: _step,
        ),
      );

      final pillsRect = widget.wordsFilterPillsRect;
      body = pillsRect == null
          ? cutout(null)
          : ValueListenableBuilder<Rect?>(
              valueListenable: pillsRect,
              builder: (context, rect, _) => cutout(rect),
            );
    } else if (widget.tour == GuideTour.condolences) {
      final isPrivate =
          step.spotlight == GuideSpotlight.condolencesPrivateMessage;
      final isForum =
          step.spotlight == GuideSpotlight.condolencesCommunityForum;
      final outlineKey = isPrivate
          ? GuidePage.condolencesPrivateMessageOutlineKey
          : isForum
          ? GuidePage.condolencesForumHeaderOutlineKey
          : GuidePage.condolencesActionsOutlineKey;
      final listenable = isPrivate
          ? widget.condolencesPrivateMessageRect
          : isForum
          ? widget.condolencesForumHeaderRect
          : widget.condolencesActionsRect;

      Widget cutout(Rect? rect) => BlockSemantics(
        child: _CutoutStep(
          rect: rect,
          outlineKey: outlineKey,
          holeRadius: step.spotlight == GuideSpotlight.condolencesReplyReact
              ? 8
              : 16,
          outlineRadius: step.spotlight == GuideSpotlight.condolencesReplyReact
              ? 12
              : 20,
          art: step.art,
          dialogueBuilder: buildDialogue,
          skipLabel: lang.t('guide_skip'),
          onSkip: _close,
          stepLabel: stepLabel,
          stepCount: steps.length,
          activeStep: _step,
        ),
      );

      body = listenable == null
          ? cutout(null)
          : ValueListenableBuilder<Rect?>(
              valueListenable: listenable,
              builder: (context, rect, _) => cutout(rect),
            );
    } else {
      body = Stack(
        // Stretch every child to the route's full size so the dim layer can
        // never take its size from the bubble above it.
        fit: StackFit.expand,
        children: [
          ColoredBox(
            key: GuidePage.scrimKey,
            color: AppColors.charcoal.withValues(alpha: GuidePage.scrimOpacity),
          ),
          switch (step.spotlight) {
            GuideSpotlight.topBar => _TopBarStep(
              art: step.art,
              greeting: greeting,
              helpTooltip: lang.t('guide_help_tooltip'),
              dialogueBuilder: buildDialogue,
              skipLabel: lang.t('guide_skip'),
              onSkip: _close,
              stepLabel: stepLabel,
              stepCount: steps.length,
              activeStep: _step,
            ),
            GuideSpotlight.abuloy => _AbuloyStep(
              art: step.art,
              dialogueBuilder: buildDialogue,
              skipLabel: lang.t('guide_skip'),
              onSkip: _close,
              stepLabel: stepLabel,
              stepCount: steps.length,
              activeStep: _step,
            ),
            GuideSpotlight.bottomNav => _NavStep(
              art: step.art,
              dialogueBuilder: buildDialogue,
              skipLabel: lang.t('guide_skip'),
              onSkip: _close,
              stepLabel: stepLabel,
              stepCount: steps.length,
              activeStep: _step,
            ),
            // Gallery, Family, and Words stops never appear inside the homepage
            // tour; those tours are built above, with their own cut-out scrim.
            GuideSpotlight.gallerySearchBar ||
            GuideSpotlight.galleryFilterPills ||
            GuideSpotlight.galleryFeaturedCard ||
            GuideSpotlight.familyPan ||
            GuideSpotlight.familyMember ||
            GuideSpotlight.familyZoom ||
            GuideSpotlight.wordsFilterPills ||
            GuideSpotlight.condolencesPrivateMessage ||
            GuideSpotlight.condolencesCommunityForum ||
            GuideSpotlight.condolencesReplyReact => const SizedBox.shrink(),
          },
        ],
      );
    }

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.escape): _close,
        const SingleActivator(LogicalKeyboardKey.arrowRight): _advance,
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () {
          if (_step > 0) _goToStep(_step - 1);
        },
      },
      child: Focus(
        autofocus: true,
        child: PopScope(
          // Back goes to the previous stop; on the first stop it uses the same
          // finish path as Done and Skip.
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) {
              // Some other route owner popped us. Mark/scroll, but do not pop
              // again from this already-disposed route.
              _finishGuide(closeRoute: false);
            } else if (_step > 0) {
              _goToStep(_step - 1);
            } else {
              _finishGuide();
            }
          },
          child: AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.light.copyWith(
              statusBarColor: Colors.transparent,
              systemNavigationBarColor: AppColors.charcoal,
            ),
            // Transparent so the route below (Home, Settings, or Gallery) shows
            // through the scrim. The route itself is pushed with `opaque: false`.
            child: Scaffold(
              backgroundColor: Colors.transparent,
              // Keep the dim layer edge to edge. With the default `true`, any
              // bottom inset (an on-screen keyboard, for instance) would shrink
              // the body and leave a bright strip of the app undimmed.
              resizeToAvoidBottomInset: false,
              body: body,
            ),
          ),
        ),
      ),
    );
  }
}

/// Short-viewport (landscape phone) layout: Nanay, Skip, and the progress
/// dots sit in a left rail; the bubble uses the remaining width and full
/// height. The bubble's body scrolls inside a capped card when needed, so the
/// 56px Next button never falls below the viewport.
class _LandscapeLayout extends StatelessWidget {
  final GuideArt art;
  final _DialogueBuilder dialogueBuilder;
  final String skipLabel;
  final VoidCallback onSkip;
  final String stepLabel;
  final int stepCount;
  final int activeStep;

  /// Space reserved on the right for the lit Abuloy coin.
  final double rightInset;

  const _LandscapeLayout({
    required this.art,
    required this.dialogueBuilder,
    required this.skipLabel,
    required this.onSkip,
    required this.stepLabel,
    required this.stepCount,
    required this.activeStep,
    this.rightInset = 0,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final railWidth = (width * 0.28).clamp(120.0, 185.0);

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 8, 20 + rightInset, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: railWidth,
            child: Column(
              children: [
                Expanded(
                  // Expand the box before the asset decodes; otherwise a
                  // not-yet-loaded Image reports zero intrinsic width and the
                  // figure vanishes.
                  child: SizedBox.expand(
                    child: ExcludeSemantics(
                      child: _AliveVector(art: art, fit: BoxFit.contain),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                child: dialogueBuilder(showArt: false),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Top-bar stop: the real brand bar stays lit at the very top, and Nanay's
/// bubble sits immediately below it. The rest of the screen shows the dimmed
/// app, with the real nav still visible but not spotlighted.
class _TopBarStep extends StatelessWidget {
  final GuideArt art;
  final String? greeting;
  final String helpTooltip;
  final _DialogueBuilder dialogueBuilder;
  final String skipLabel;
  final VoidCallback onSkip;
  final String stepLabel;
  final int stepCount;
  final int activeStep;

  const _TopBarStep({
    required this.art,
    required this.greeting,
    required this.helpTooltip,
    required this.dialogueBuilder,
    required this.skipLabel,
    required this.onSkip,
    required this.stepLabel,
    required this.stepCount,
    required this.activeStep,
  });

  @override
  Widget build(BuildContext context) {
    final short = MediaQuery.sizeOf(context).height < 500;

    return Column(
      children: [
        // Outside SafeArea on purpose: AppBrandBar applies the status-bar
        // inset itself, exactly like it does on Home.
        _LitTopBar(greeting: greeting, helpTooltip: helpTooltip),
        Expanded(
          child: SafeArea(
            top: false,
            child: short
                ? _LandscapeLayout(
                    art: art,
                    dialogueBuilder: dialogueBuilder,
                    skipLabel: skipLabel,
                    onSkip: onSkip,
                    stepLabel: stepLabel,
                    stepCount: stepCount,
                    activeStep: activeStep,
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: dialogueBuilder(showTopConnector: true),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

/// Abuloy stop: the floating coin stays lit at its real dock — next to
/// Nanay's portrait — while Nanay's bubble sits beneath it with an arrow.
class _AbuloyStep extends StatelessWidget {
  final GuideArt art;
  final _DialogueBuilder dialogueBuilder;
  final String skipLabel;
  final VoidCallback onSkip;
  final String stepLabel;
  final int stepCount;
  final int activeStep;

  const _AbuloyStep({
    required this.art,
    required this.dialogueBuilder,
    required this.skipLabel,
    required this.onSkip,
    required this.stepLabel,
    required this.stepCount,
    required this.activeStep,
  });

  /// Gap between the coin's ring and the bouncing pointer. The pointer's
  /// bounce lifts it 6px, so 8 keeps a 2px breathing space at the peak.
  static const double _arrowGap = 8;

  /// Breathing room between the pointer and the bubble card.
  static const double _arrowToBubble = 8;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final padding = MediaQuery.paddingOf(context);
    final short = size.height < 500;
    // Same dock as the live touch: next to Nanay's portrait on the right.
    // The ring is 8px larger than the 60px coin on every side, so shifting
    // it up by 8px leaves the coin itself on the docked spot.
    final ringTop = AbuloyTouch.dockTopFor(size) - 8;
    final ringBottom = ringTop + _HighlightedAbuloy.ringSize;
    // The pointer sits in the clear scrim between the coin and the bubble.
    // Reserve its height plus a gap in the dialogue's top padding: without
    // that, the bubble card (taller than the artwork on phones) started above
    // the arrow and swallowed it — cream on cream, right over the back button.
    final arrowTop = ringBottom + _arrowGap;
    final dialogueTop = math.max(
      0.0,
      arrowTop + _TourBouncingArrow.size + _arrowToBubble - padding.top,
    );

    return Stack(
      children: [
        if (short)
          Positioned.fill(
            child: SafeArea(
              child: _LandscapeLayout(
                art: art,
                dialogueBuilder: dialogueBuilder,
                skipLabel: skipLabel,
                onSkip: onSkip,
                stepLabel: stepLabel,
                stepCount: stepCount,
                activeStep: activeStep,
                // Leave the right edge to the lit coin.
                rightInset: _HighlightedAbuloy.ringSize + 8,
              ),
            ),
          )
        else
          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20, dialogueTop, 20, 16),
              child: Align(
                alignment: Alignment.topCenter,
                child: dialogueBuilder(),
              ),
            ),
          ),
        Positioned(
          right: 20 - 8,
          top: ringTop,
          width: _HighlightedAbuloy.ringSize,
          height: _HighlightedAbuloy.ringSize,
          child: const _HighlightedAbuloy(),
        ),
        if (!short)
          Positioned(
            // Centred under the coin: the docked coin's centre is 50px from
            // the screen's right edge (the 20px dock margin plus half the
            // 60px touch), minus half the pointer's width.
            right: 20 + AbuloyTouch.size / 2 - _TourBouncingArrow.size / 2,
            top: arrowTop,
            child: const _TourBouncingArrow(pointingUp: true),
          ),
      ],
    );
  }
}

/// The same coin the app floats on every tab. Inert: the bubble's Next button
/// moves the tour on.
class _HighlightedAbuloy extends StatelessWidget {
  /// Ring diameter: the 60px [AbuloyTouchVisual] plus 8px breathing room.
  static const double ringSize = AbuloyTouch.size + 16;

  const _HighlightedAbuloy();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Soft gold lift so the coin reads as the spotlight target.
            Container(
              width: ringSize,
              height: ringSize,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
              ),
            ),
            const AbuloyTouchVisual(),
            // Same gold dashed outline as the Gallery spotlight.
            const Positioned.fill(
              child: CustomPaint(
                painter: _DashedRoundedBorderPainter(
                  color: AppColors.gold,
                  radius: ringSize / 2,
                  strokeWidth: 2,
                  dash: 6,
                  gap: 4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Nav stop: Nanay's bubble sits just above the lit nav, exactly like the
/// first version of the spotlight.
class _NavStep extends StatelessWidget {
  final GuideArt art;
  final _DialogueBuilder dialogueBuilder;
  final String skipLabel;
  final VoidCallback onSkip;
  final String stepLabel;
  final int stepCount;
  final int activeStep;

  const _NavStep({
    required this.art,
    required this.dialogueBuilder,
    required this.skipLabel,
    required this.onSkip,
    required this.stepLabel,
    required this.stepCount,
    required this.activeStep,
  });

  @override
  Widget build(BuildContext context) {
    final short = MediaQuery.sizeOf(context).height < 500;

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Expanded(
            child: short
                ? _LandscapeLayout(
                    art: art,
                    dialogueBuilder: dialogueBuilder,
                    skipLabel: skipLabel,
                    onSkip: onSkip,
                    stepLabel: stepLabel,
                    stepCount: stepCount,
                    activeStep: activeStep,
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: math.max(0, constraints.maxHeight - 32),
                          ),
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: dialogueBuilder(showBottomConnector: true),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          const _HighlightedNav(),
        ],
      ),
    );
  }
}

/// Gallery stop: a hole is cut in the scrim over one real control (the search
/// field or the filter-pill row), so it stays at full brightness while
/// everything else dims. Nanay's bubble sits just below it, with a small
/// arrow pointing back up.
class _CutoutStep extends StatelessWidget {
  /// Measured global rect of the control. Null only if the caller failed to
  /// measure it; the fallback still explains the step, just without the lit
  /// cut-out.
  final Rect? rect;

  /// Identifies the cutout target so each stop has its own test key.
  final Key outlineKey;

  /// Corner radius of the hole (matching the real control).
  final double holeRadius;

  /// Corner radius of the dashed ring drawn just outside the hole. It should
  /// echo the control's rounded corners rather than the hole's exact radius.
  final double outlineRadius;

  /// A second control inside the lit area (the gold Huling Araw pill). Its
  /// rect arrives after the Gallery slides the row into place.
  final ValueListenable<Rect?>? extraHighlight;
  final Key? extraHighlightKey;

  /// When true, the cutout spans most of the screen (e.g. the pannable family
  /// tree), so Nanay and the speech bubble float cleanly at the bottom over
  /// the lower portion of the lit area instead of squeezing above it.
  final bool overlayDialogueAtBottom;

  /// When true, renders an animated pointing-hand drag gesture over the lit
  /// area to visually demonstrate dragging/panning the screen.
  final bool showPanHandHint;

  final GuideArt art;
  final _DialogueBuilder dialogueBuilder;
  final String skipLabel;
  final VoidCallback onSkip;
  final String stepLabel;
  final int stepCount;
  final int activeStep;

  const _CutoutStep({
    required this.rect,
    required this.outlineKey,
    required this.art,
    required this.dialogueBuilder,
    required this.skipLabel,
    required this.onSkip,
    required this.stepLabel,
    required this.stepCount,
    required this.activeStep,
    this.holeRadius = 14,
    this.outlineRadius = 20,
    this.extraHighlight,
    this.extraHighlightKey,
    this.overlayDialogueAtBottom = false,
    this.showPanHandHint = false,
  });

  /// The smallest bubble box that still fits a title, the 56px action, and
  /// the dense gaps. Below this the whole dialogue scrolls instead.
  static const double _minDialogueHeight = 120;

  @override
  Widget build(BuildContext context) {
    final rect = this.rect;
    final size = MediaQuery.sizeOf(context);
    // The portrait art and bubble stack needs roughly 600px of height. Below
    // that, use the landscape rail so the bubble's actions stay on screen.
    final short = size.height < 600;

    if (rect == null) return _fallback(context);

    final topPadding = MediaQuery.paddingOf(context).top;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final spaceBelow = size.height - rect.bottom - 24;
    final spaceAbove = rect.top - topPadding - 24;
    final placeAbove =
        !overlayDialogueAtBottom && spaceBelow < 220 && spaceAbove > spaceBelow;

    final contentPadding = overlayDialogueAtBottom
        ? EdgeInsets.fromLTRB(
            20,
            topPadding + 16,
            20,
            math.max(20.0, bottomPadding + 104.0),
          )
        : placeAbove
        ? EdgeInsets.fromLTRB(
            20,
            topPadding + 4,
            20,
            math.max(8.0, size.height - rect.top + 6),
          )
        : EdgeInsets.fromLTRB(
            20,
            math.min(size.height - 40, rect.bottom + 16),
            20,
            8,
          );

    return Stack(
      children: [
        // The scrim itself, with a rounded hole at the control. The route
        // below is non-opaque, so the live control shows through untouched.
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            // Swallow taps on the lit control: the guide, not the app, owns
            // the screen until it closes.
            onTap: () {},
            child: CustomPaint(
              key: GuidePage.spotlightScrimKey,
              painter: _CutoutScrimPainter(
                hole: rect,
                radius: holeRadius,
                color: AppColors.charcoal.withValues(
                  alpha: GuidePage.scrimOpacity,
                ),
              ),
            ),
          ),
        ),
        // Solid gold outline hugging the hole.
        Positioned.fromRect(
          rect: rect.inflate(5),
          child: IgnorePointer(
            child: Container(
              key: outlineKey,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(outlineRadius),
                border: Border.all(
                  color: AppColors.paleGold,
                  width: 2.2,
                ),
              ),
            ),
          ),
        ),
        // Second ring for a named control inside the lit area (the gold
        // Huling Araw pill). Hidden until the Gallery reports its rect.
        if (extraHighlight != null)
          Positioned.fill(
            child: IgnorePointer(
              child: ValueListenableBuilder<Rect?>(
                valueListenable: extraHighlight!,
                builder: (context, extra, _) {
                  if (extra == null) return const SizedBox.shrink();
                  final ring = extra.inflate(3);
                  return Stack(
                    children: [
                      Positioned.fromRect(
                        rect: ring,
                        child: Container(
                          key: extraHighlightKey,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppColors.paleGold,
                              width: 2.2,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        // Animated pointing-hand drag hint over the lit pannable area.
        if (showPanHandHint)
          Positioned(
            left: rect.left,
            right: size.width - rect.right,
            top: rect.top + math.min(rect.height * 0.36, 175.0),
            child: const IgnorePointer(
              child: ExcludeSemantics(
                child: Center(child: PanHandHint()),
              ),
            ),
          ),
        Positioned.fill(
          child: Padding(
            padding: contentPadding,
            child: short
                ? _LandscapeLayout(
                    art: art,
                    dialogueBuilder: dialogueBuilder,
                    skipLabel: skipLabel,
                    onSkip: onSkip,
                    stepLabel: stepLabel,
                    stepCount: stepCount,
                    activeStep: activeStep,
                  )
                : Column(
                    children: [
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final compact =
                                MediaQuery.sizeOf(context).width < 720;
                            final baseArtHeight = compact
                                ? _Dialogue.compactArtHeight
                                : _Dialogue.wideArtHeight;
                            final dialogueMax = math.max(
                              0.0,
                              constraints.maxHeight - 16,
                            );
                            // Keep Nanay visible when the lit control leaves
                            // only a narrow strip for the dialogue. Scaling
                            // the pose down is much friendlier than dropping
                            // it entirely, which used to leave the first
                            // Pakikiramay stops with text only.
                            final fittedArtHeight = math.min(
                              baseArtHeight,
                              dialogueMax,
                            );
                            // Too tight for even the title and the 56px
                            // action? Let the whole dialogue scroll instead
                            // of forcing the card to overflow.
                            final fitsBubble =
                                dialogueMax >= _minDialogueHeight;
                            final showArt =
                                fitsBubble &&
                                fittedArtHeight >= _Dialogue.minArtHeight;
                            final bubbleMaxHeight =
                                dialogueMax >= _Dialogue.minBubbleHeight
                                ? dialogueMax
                                : null;
                            final dialogue = dialogueBuilder(
                              maxHeight: bubbleMaxHeight,
                              artHeight: showArt ? fittedArtHeight : null,
                              showArt: showArt,
                              showTopConnector:
                                  !overlayDialogueAtBottom && !placeAbove,
                              showBottomConnector:
                                  !overlayDialogueAtBottom && placeAbove,
                              alignPointerLeft:
                                  rect.center.dx < size.width * 0.45,
                            );

                            return Align(
                              alignment: (overlayDialogueAtBottom || placeAbove)
                                  ? Alignment.bottomCenter
                                  : Alignment.topCenter,
                              child: SingleChildScrollView(
                                child: dialogue,
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  /// Used only when the caller could not supply a rect: dim the whole app and
  /// still explain the control, so the visitor is never left without guidance.
  Widget _fallback(BuildContext context) {
    return ColoredBox(
      key: GuidePage.scrimKey,
      color: AppColors.charcoal.withValues(alpha: GuidePage.scrimOpacity),
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: dialogueBuilder(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Gentle looping pointing-hand animation showing a finger touching and
/// dragging horizontally across the screen.
class PanHandHint extends StatefulWidget {
  const PanHandHint({super.key});

  @override
  State<PanHandHint> createState() => _PanHandHintState();
}

class _PanHandHintState extends State<PanHandHint>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  @override
  void initState() {
    super.initState();
    _controller.repeat();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = reducedMotion ? 0.5 : _controller.value;

        // 0.00–0.16: fade in & press down on the right
        // 0.16–0.74: drag smoothly from right (+44) to left (-44) with a subtle arc
        // 0.74–0.90: release & fade out
        // 0.90–1.00: brief pause before repeating
        double dx = 0;
        double dy = 0;
        double opacity = 1.0;
        double scale = 1.0;

        if (!reducedMotion) {
          if (t < 0.16) {
            final p = Curves.easeOut.transform(t / 0.16);
            dx = 44.0;
            opacity = p;
            scale = 1.08 - 0.14 * p;
          } else if (t < 0.74) {
            final p = Curves.easeInOutCubic.transform((t - 0.16) / 0.58);
            dx = 44.0 - 88.0 * p;
            dy = -math.sin(p * math.pi) * 8.0;
            opacity = 1.0;
            scale = 0.94;
          } else if (t < 0.90) {
            final p = Curves.easeIn.transform((t - 0.74) / 0.16);
            dx = -44.0;
            opacity = 1.0 - p;
            scale = 0.94 + 0.12 * p;
          } else {
            dx = 44.0;
            opacity = 0.0;
          }
        }

        return SizedBox(
          width: 196,
          height: 82,
          child: Center(
            child: Transform.translate(
              offset: Offset(dx, dy),
              child: Opacity(
                opacity: opacity.clamp(0.0, 1.0),
                child: Transform.scale(
                  scale: scale,
                  child: Icon(
                    Icons.touch_app_rounded,
                    color: AppColors.sage,
                    size: 44,
                    shadows: [
                      Shadow(
                        color: AppColors.white.withValues(alpha: 0.92),
                        blurRadius: 6,
                      ),
                      Shadow(
                        color: AppColors.warmDark.withValues(alpha: 0.25),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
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

/// Fills the screen with the scrim except for a rounded hole where a real
/// Gallery control sits. The route underneath is non-opaque, so the control
/// shows through at full brightness.
class _CutoutScrimPainter extends CustomPainter {
  final Rect hole;
  final Color color;
  final double radius;

  const _CutoutScrimPainter({
    required this.hole,
    required this.color,
    this.radius = 14,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Even-odd fill instead of Path.combine(difference): on Flutter web
    // (CanvasKit/Skwasm) the difference op fails when the cutout is fully
    // contained by the screen rect, turning the scrim into a full-screen
    // cover (flutter/flutter#124675). Even-odd works on every renderer.
    final scrim = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRRect(RRect.fromRectAndRadius(hole, Radius.circular(radius)));
    canvas.drawPath(
      scrim,
      Paint()
        ..color = color
        ..isAntiAlias = true,
    );
  }

  @override
  bool shouldRepaint(covariant _CutoutScrimPainter oldDelegate) {
    return oldDelegate.hole != hole ||
        oldDelegate.color != color ||
        oldDelegate.radius != radius;
  }
}

/// Paints a rounded, dashed outline used to ring the control a guide step is
/// pointing at. The same gold dashed language is used around the "Huling Araw"
/// pill and the lit navigation.
class _DashedRoundedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;
  final double strokeWidth;
  final double dash;
  final double gap;

  const _DashedRoundedBorderPainter({
    required this.color,
    this.radius = 30,
    this.strokeWidth = 2,
    this.dash = 7,
    this.gap = 5,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(1, 1, size.width - 2, size.height - 2);
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = math.min(distance + dash, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance = end + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRoundedBorderPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.radius != radius ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.dash != dash ||
        oldDelegate.gap != gap;
  }
}

/// The real brand bar, fully lit — untouched design, wrapped in a sleek
/// luminous solid gold rounded outline.
class _LitTopBar extends StatelessWidget {
  final String? greeting;
  final String helpTooltip;

  const _LitTopBar({required this.greeting, required this.helpTooltip});

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    return ExcludeSemantics(
      child: Padding(
        padding: EdgeInsets.fromLTRB(10, topInset + 6, 10, 6),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: AppColors.paleGold,
              width: 2.2,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: AppBrandBar(
                greeting: greeting,
                helpTooltip: helpTooltip,
                showBottomBorder: false,
                onHelpTap: () {},
                onSettingsTap: () {},
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Static pointer arrow that draws attention to the currently highlighted
/// target.
class _TourBouncingArrow extends StatelessWidget {
  /// Icon size. Shared with the Abuloy stop so the gap reserved above the
  /// bubble always matches the pointer that fills it.
  static const double size = 28;

  final bool pointingUp;

  const _TourBouncingArrow({this.pointingUp = true});

  @override
  Widget build(BuildContext context) {
    const cream = AppColors.cream;

    return Icon(
      pointingUp
          ? Icons.arrow_upward_rounded
          : Icons.arrow_downward_rounded,
      size: _TourBouncingArrow.size,
      color: cream,
    );
  }
}

// -- Nanay + speech bubble ------------------------------------------------
/// Builds the bubble for a step, optionally capped to the height available in
/// a short viewport. The landscape rail supplies the artwork separately.
typedef _DialogueBuilder =
    Widget Function({
      double? maxHeight,
      double? artHeight,
      bool showArt,
      bool showTopConnector,
      bool showBottomConnector,
      bool alignPointerLeft,
    });

class _TopBarGuideItem {
  final Widget icon;
  final String title;
  final String subtitle;

  const _TopBarGuideItem({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
}

List<_TopBarGuideItem> _guideItemsForSpotlight(
  GuideSpotlight spotlight,
  LanguageProvider lang,
  String body,
) {
  const iconColor = AppColors.warmDark;
  if (spotlight == GuideSpotlight.topBar) {
    return _topBarGuideItems(lang);
  }
  final (IconData icon, String label) = switch (spotlight) {
    GuideSpotlight.bottomNav => (
      Icons.explore_outlined,
      lang.isEnglish
          ? 'Pages'
          : (lang.isBicol ? 'Mga Pahina' : 'Mga Pahina'),
    ),
    GuideSpotlight.abuloy => (
      Icons.volunteer_activism_outlined,
      lang.isEnglish ? 'Abuloy' : 'Abuloy',
    ),
    GuideSpotlight.gallerySearchBar => (
      Icons.search_rounded,
      lang.isEnglish
          ? 'Search'
          : (lang.isBicol ? 'Maghanap' : 'Maghanap'),
    ),
    GuideSpotlight.galleryFilterPills => (
      Icons.filter_list_rounded,
      lang.isEnglish
          ? 'Categories'
          : (lang.isBicol ? 'Mga Kategorya' : 'Mga Kategorya'),
    ),
    GuideSpotlight.galleryFeaturedCard => (
      Icons.play_circle_outline_rounded,
      lang.isEnglish ? 'Slideshow' : 'Mga Tampok',
    ),
    GuideSpotlight.familyPan => (
      Icons.open_with_rounded,
      lang.isEnglish
          ? 'Drag & Explore'
          : (lang.isBicol ? 'Guyodon an Screen' : 'I-drag ang Screen'),
    ),
    GuideSpotlight.familyMember => (
      Icons.account_tree_outlined,
      lang.isEnglish
          ? 'Family Tree'
          : (lang.isBicol ? 'Puon kan Pamilya' : 'Puno ng Pamilya'),
    ),
    GuideSpotlight.familyZoom => (
      Icons.zoom_in_rounded,
      lang.isEnglish
          ? 'Zoom In & Out'
          : (lang.isBicol ? 'Zoom In asin Out' : 'Zoom In at Out'),
    ),
    GuideSpotlight.wordsFilterPills => (
      Icons.format_quote_rounded,
      lang.isEnglish ? 'Filter Quotes' : 'Piliin ang Nagsabi',
    ),
    GuideSpotlight.condolencesPrivateMessage => (
      Icons.mail_outline_rounded,
      lang.isEnglish ? 'Private Note' : 'Pribadong Mensahe',
    ),
    GuideSpotlight.condolencesCommunityForum => (
      Icons.forum_outlined,
      lang.isEnglish ? 'Condolence Wall' : 'Pakikiramay',
    ),
    GuideSpotlight.condolencesReplyReact => (
      Icons.favorite_border_rounded,
      lang.isEnglish ? 'React & Reply' : 'Mag-react at Sumagot',
    ),
    GuideSpotlight.topBar => (Icons.help_outline_rounded, 'Gabay'),
  };
  return [
    _TopBarGuideItem(
      icon: Icon(icon, size: 19, color: iconColor),
      title: label,
      subtitle: body,
    ),
  ];
}

List<_TopBarGuideItem> _topBarGuideItems(LanguageProvider lang) {
  const iconColor = AppColors.warmDark;
  if (lang.isEnglish) {
    return const [
      _TopBarGuideItem(
        icon: Icon(Icons.help_outline_rounded, size: 19, color: iconColor),
        title: 'Guide',
        subtitle: 'Learn how to use the app.',
      ),
      _TopBarGuideItem(
        icon: TopBarGlobeIcon(size: 18, color: iconColor),
        title: 'Language',
        subtitle: 'Choose: TL, BC, or EN.',
      ),
      _TopBarGuideItem(
        icon: TopBarMenuIcon(size: 18, color: iconColor),
        title: 'Menu',
        subtitle: 'Open Settings.',
      ),
    ];
  }
  if (lang.isBicol) {
    return const [
      _TopBarGuideItem(
        icon: Icon(Icons.help_outline_rounded, size: 19, color: iconColor),
        title: 'Giya',
        subtitle: 'Basahon kun paano gamiton an app.',
      ),
      _TopBarGuideItem(
        icon: TopBarGlobeIcon(size: 18, color: iconColor),
        title: 'Tataramon',
        subtitle: 'Pumili: TL, BC, o EN.',
      ),
      _TopBarGuideItem(
        icon: TopBarMenuIcon(size: 18, color: iconColor),
        title: 'Menu',
        subtitle: 'Buksan an mga Setting.',
      ),
    ];
  }
  return const [
    _TopBarGuideItem(
      icon: Icon(Icons.help_outline_rounded, size: 19, color: iconColor),
      title: 'Gabay',
      subtitle: 'Basahin kung paano gamitin ang app.',
    ),
    _TopBarGuideItem(
      icon: TopBarGlobeIcon(size: 18, color: iconColor),
      title: 'Wika',
      subtitle: 'Pumili: TL, BC, o EN.',
    ),
    _TopBarGuideItem(
      icon: TopBarMenuIcon(size: 18, color: iconColor),
      title: 'Menu',
      subtitle: 'Buksan ang mga Setting.',
    ),
  ];
}

class _Dialogue extends StatelessWidget {
  /// The portrait figure's height on phones. Shared with [_CutoutStep] so the
  /// guide only shows art when there is actually room for it.
  static const double compactArtHeight = 240;

  /// The portrait figure's height on wider screens.
  static const double wideArtHeight = 390;

  /// The smallest scaled pose that still reads as Nanay. Below this the
  /// dialogue keeps its text-only fallback instead of showing a tiny figure.
  static const double minArtHeight = 115;

  /// Smallest capped bubble that can hold the title, action, and one line of
  /// copy without overflowing. Below this the outer guide scroll view handles
  /// the full-height bubble instead.
  static const double minBubbleHeight = 160;

  final GuideArt art;
  final String title;
  final String body;
  final List<_TopBarGuideItem>? topBarItems;
  final String nextLabel;
  final VoidCallback onNext;
  final VoidCallback? onBack;
  final String? skipLabel;
  final VoidCallback? onSkip;
  final bool compact;
  final double? maxHeight;
  final double? artHeight;
  final bool showArt;
  final bool showTopConnector;
  final bool showBottomConnector;
  final bool alignPointerLeft;
  final int stepCount;
  final int activeStep;
  final String stepLabel;

  const _Dialogue({
    required this.art,
    required this.title,
    required this.body,
    this.topBarItems,
    required this.nextLabel,
    required this.onNext,
    this.onBack,
    this.skipLabel,
    this.onSkip,
    required this.compact,
    this.maxHeight,
    this.artHeight,
    this.showArt = true,
    this.showTopConnector = false,
    this.showBottomConnector = false,
    this.alignPointerLeft = false,
    required this.stepCount,
    required this.activeStep,
    required this.stepLabel,
  });

  @override
  Widget build(BuildContext context) {
    final artworkHeight =
        artHeight ?? (compact ? compactArtHeight : wideArtHeight);

    final bubble = _AnimatedSpeechBubble(
      activeStep: activeStep,
      child: _SpeechBubble(
        title: title,
        body: body,
        topBarItems: topBarItems,
        nextLabel: nextLabel,
        onNext: onNext,
        onBack: onBack,
        skipLabel: skipLabel,
        onSkip: onSkip,
        compact: compact,
        maxHeight: maxHeight,
        showTopPointer: showTopConnector,
        showBottomPointer: showBottomConnector,
        alignPointerLeft: alignPointerLeft,
        stepCount: stepCount,
        activeStep: activeStep,
        stepLabel: stepLabel,
      ),
    );

    if (!showArt) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: bubble,
        ),
      );
    }

    final artWidth = artworkHeight * (compact ? 0.42 : 0.44);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Row(
          crossAxisAlignment: showTopConnector
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.end,
          children: [
            ExcludeSemantics(
              child: _AliveVector(
                art: art,
                width: artWidth,
                height: artworkHeight,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Align(
                alignment: showTopConnector
                    ? Alignment.topLeft
                    : Alignment.bottomLeft,
                child: bubble,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Static wrapper for the vector illustration.
class _AliveVector extends StatelessWidget {
  final GuideArt art;
  final double? width;
  final double? height;
  final BoxFit fit;

  const _AliveVector({
    required this.art,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
  });

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      art.asset,
      key: ValueKey(art),
      fit: fit,
      alignment: Alignment.bottomCenter,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
      frameBuilder: guideArtFrameBuilder,
      excludeFromSemantics: true,
    );

    return SizedBox(width: width, height: height, child: image);
  }
}

/// Static wrapper for the speech bubble dialog bar.
class _AnimatedSpeechBubble extends StatelessWidget {
  final Widget child;
  final int activeStep;

  const _AnimatedSpeechBubble({required this.child, required this.activeStep});

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(key: ValueKey(activeStep), child: child);
  }
}

class _BubblePointerPainter extends CustomPainter {
  final Color color;
  final bool pointingUp;

  const _BubblePointerPainter({
    required this.color,
    required this.pointingUp,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    if (pointingUp) {
      path
        ..moveTo(0, size.height)
        ..lineTo(size.width / 2, 0)
        ..lineTo(size.width, size.height)
        ..close();
    } else {
      path
        ..moveTo(0, 0)
        ..lineTo(size.width / 2, size.height)
        ..lineTo(size.width, 0)
        ..close();
    }
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _BubblePointerPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.pointingUp != pointingUp;
}

class _SpeechBubble extends StatelessWidget {
  final String title;
  final String body;
  final List<_TopBarGuideItem>? topBarItems;
  final String nextLabel;
  final VoidCallback onNext;
  final VoidCallback? onBack;
  final String? skipLabel;
  final VoidCallback? onSkip;
  final bool compact;
  final double? maxHeight;
  final bool showTopPointer;
  final bool showBottomPointer;
  final bool alignPointerLeft;
  final int? stepCount;
  final int? activeStep;
  final String? stepLabel;

  const _SpeechBubble({
    required this.title,
    required this.body,
    this.topBarItems,
    required this.nextLabel,
    required this.onNext,
    this.onBack,
    this.skipLabel,
    this.onSkip,
    this.compact = false,
    this.maxHeight,
    this.showTopPointer = false,
    this.showBottomPointer = false,
    this.alignPointerLeft = false,
    this.stepCount,
    this.activeStep,
    this.stepLabel,
  });

  static const Color _bubbleFill = AppColors.parchment;
  static const Color _accentGreen = AppColors.sage;
  static const Color _badgeFill = AppColors.sandBorder;

  Widget _buildContent() {
    final items = topBarItems;
    if (items != null && items.isNotEmpty) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: _badgeFill,
                    shape: BoxShape.circle,
                  ),
                  child: Center(child: items[i].icon),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        items[i].title,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                          color: AppColors.warmDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        items[i].subtitle,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          height: 1.3,
                          color: AppColors.warmMid,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      );
    }

    return Text(
      body,
      style: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: AppColors.warmMid,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalSteps = stepCount ?? 1;
    final currentStep = activeStep ?? 0;
    final isLast = currentStep >= totalSteps - 1;

    final card = Container(
      constraints: BoxConstraints(
        maxWidth: 312,
        maxHeight: maxHeight ?? double.infinity,
      ),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      decoration: BoxDecoration(
        color: _bubbleFill,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.warmDark.withValues(alpha: 0.28),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                      height: 1.2,
                      color: AppColors.warmDark,
                    ),
                  ),
                ),
              ),
              if (onBack != null) ...[
                const SizedBox(width: 8),
                InkWell(
                  onTap: onBack,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: _badgeFill,
                    ),
                    child: const Icon(
                      Icons.arrow_back_rounded,
                      size: 14,
                      color: AppColors.warmDark,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          if (maxHeight == null)
            _buildContent()
          else
            Flexible(
              child: SingleChildScrollView(child: _buildContent()),
            ),
          const SizedBox(height: 18),
          Row(
            children: [
              if (!isLast && onSkip != null)
                TextButton(
                  onPressed: onSkip,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.warmMid,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 40),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    skipLabel ?? 'Skip',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: compact ? 13.5 : 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.warmMid,
                    ),
                  ),
                )
              else
                const SizedBox.shrink(),
              if (totalSteps > 1)
                Expanded(
                  child: Center(
                    child: Semantics(
                      label: stepLabel,
                      child: ExcludeSemantics(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(totalSteps, (i) {
                            final active = i == currentStep;
                            return Container(
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              width: active ? 22 : 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: active
                                    ? _accentGreen
                                    : AppColors.stoneBorder,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            );
                          }),
                        ),
                      ),
                    ),
                  ),
                )
              else
                const Spacer(),
              FilledButton(
                onPressed: onNext,
                style: FilledButton.styleFrom(
                  backgroundColor: _accentGreen,
                  foregroundColor: AppColors.linen,
                  minimumSize: const Size(0, 42),
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 18 : 22,
                  ),
                  shape: const StadiumBorder(),
                  elevation: 0,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  textStyle: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: compact ? 13.5 : 14.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.1,
                  ),
                ),
                child: Text(
                  nextLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );

    if (!showTopPointer && !showBottomPointer) return card;

    final pointerPadding = alignPointerLeft
        ? const EdgeInsets.only(left: 28)
        : const EdgeInsets.only(right: 44);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: alignPointerLeft
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.end,
      children: [
        if (showTopPointer)
          Padding(
            padding: pointerPadding,
            child: const CustomPaint(
              size: Size(20, 10),
              painter: _BubblePointerPainter(
                color: _bubbleFill,
                pointingUp: true,
              ),
            ),
          ),
        card,
        if (showBottomPointer)
          Padding(
            padding: pointerPadding,
            child: const CustomPaint(
              size: Size(20, 10),
              painter: _BubblePointerPainter(
                color: _bubbleFill,
                pointingUp: false,
              ),
            ),
          ),
      ],
    );
  }
}

// -- Lit nav bar ----------------------------------------------------------
class _HighlightedNav extends StatelessWidget {
  const _HighlightedNav();

  @override
  Widget build(BuildContext context) {
    // Keeps our floating pill AppBottomNav completely untouched, framed by a
    // luminous solid gold pill outline matching the top bar spotlight.
    return IgnorePointer(
      child: ExcludeSemantics(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            AppBottomNav(selectedIndex: 0, onTap: (_) {}),
            Positioned.fill(
              child: SafeArea(
                top: false,
                minimum: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(36),
                          border: Border.all(
                            color: AppColors.paleGold,
                            width: 2.2,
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
    );
  }
}
