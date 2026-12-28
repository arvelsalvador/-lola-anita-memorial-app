import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:provider/provider.dart';
import 'package:nita/core/constants/app_constants.dart';
import 'package:nita/core/constants/app_routes.dart';
import 'package:nita/core/utils/image_decode.dart';
import 'package:nita/core/localization/language_provider.dart';
import 'package:nita/core/utils/motion.dart';
import 'package:nita/core/utils/navigation.dart';
import 'package:nita/core/ui/responsive.dart';
import 'package:nita/controllers/guide_controller.dart';
import 'package:nita/controllers/gallery_controller.dart';
import 'package:nita/controllers/home_controller.dart';
import 'package:nita/controllers/install_prompt_controller.dart';

import 'package:nita/controllers/words_controller.dart';
import 'package:nita/controllers/condolences_controller.dart';
import 'package:nita/controllers/forum_controller.dart';
import 'package:nita/models/home_model.dart';
import 'package:nita/views/family/family_page.dart';
import 'package:nita/views/condolences/condolences_page.dart';
import 'package:nita/views/gallery/gallery_page.dart';
import 'package:nita/views/settings/settings_page.dart';
import 'package:nita/views/words/words_page.dart';
import 'package:nita/widgets/app_bottom_nav.dart';
import 'package:nita/widgets/balanced_justify_text.dart';

import 'package:nita/widgets/app_brand_bar.dart';
import 'package:nita/widgets/ornament_divider.dart';
import 'package:nita/widgets/ornamental_card.dart';
import 'package:nita/widgets/pressable_scale.dart';
import 'package:nita/widgets/reveal_on_appear.dart';
import 'package:nita/widgets/section_label.dart';
import 'package:nita/widgets/install_app_dialog.dart';
import 'package:nita/data/visitors/visitor_repository.dart';

import 'package:nita/views/guide/guide_page.dart';

part 'home_hero_header.dart';
part 'home_story_memories.dart';
part 'home_effects.dart';

/// Room kept below the memorial hero on the non-scrolling body: the top
/// bar plus a readable strip of the content panel. The hero may never
/// take more than the viewport minus this, so a short landscape phone
/// cannot push the panel off-screen.
const double _heroReservedExtent = 120;

/// The Home tab: the app shell (top bar, collapsing memorial hero, the five
/// page tabs, floating bottom nav) plus the Story tab content (quote,
/// timeline, about, cherished memories). All Home-tab UI lives in this one
/// view file.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Composition root: every feature controller is created here (and only
  // here) and injected into the views below, so views never own or mutate
  // application state themselves.
  final HomeController _controller = HomeController();
  final GalleryController _galleryController = GalleryController();
  final WordsController _wordsController = WordsController();
  final CondolencesController _condolencesController = CondolencesController();
  final ForumController _forumController = ForumController();

  // Deep-link gate guard: on the web a link/bookmark/refresh containing
  // #/home lands directly on this route and never passes the splash
  // screen, where the visitor gate lives. Home therefore re-checks the
  // gate itself. Null-equivalent: the widget renders a plain warm
  // placeholder until this local (fast) check resolves.
  final VisitorRepository _visitorRepo = const VisitorRepository();
  bool _gateChecked = false;
  bool _redirectingToSplash = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTabChanged);
    _checkVisitorGate();
  }

  /// Bounces fresh devices (deep link or refresh that skipped splash) to
  /// the splash gate. Mirrors splash's philosophy: unreadable local prefs
  /// count as "not remembered", so the visitor is greeted at the door —
  /// the gate itself never blocks (the form always lets them in).
  Future<void> _checkVisitorGate() async {
    final enteredInSession =
        context.read<GuideController?>()?.hasEnteredInfo ?? false;
    if (enteredInSession) {
      _gateChecked = true;
      return;
    }

    bool remembered = false;

    try {
      remembered = await _visitorRepo.hasVisitor();
    } catch (_) {
      remembered = false;
    }
    if (!mounted || _redirectingToSplash) return;
    final hasEntered =
        (context.read<GuideController?>()?.hasEnteredInfo ?? false) ||
        remembered;
    if (!hasEntered) {
      _redirectingToSplash = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final currentRoute = ModalRoute.of(context)?.settings.name;
        if (currentRoute != AppRoutes.splash) {
          // Replace the entire stack, not just the top route: a deep link
          // starts on '/' (splash) with '/home' pushed above it, so popping
          // first would leave two splash routes behind the gate. One splash,
          // nothing underneath — the splash is always the start of the flow.
          Navigator.of(
            context,
          ).pushNamedAndRemoveUntil(AppRoutes.splash, (route) => false);
        }
      });
      return;
    }
    final guideController = context.read<GuideController?>();
    if (guideController != null && !guideController.hasEnteredInfo) {
      guideController.setHasEnteredInfo(true);
    }
    setState(() => _gateChecked = true);
    // Offer the browser install prompt once Home is actually visible.
    unawaited(showInstallPromptIfEligible(context));
    // Guide auto-start is managed by GuideController in HomeShell.
  }

  /// Opens the illustrated guide once per device, after the gate has let the
  /// visitor in. Runs in a post-frame callback so it never pushes a route
  /// during build, and checks that Home is still the current route so a fast
  /// `?` tap (or a settings push) can't stack a second guide.

  void _onTabChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_onTabChanged);
    _controller.dispose();
    _galleryController.dispose();
    _wordsController.dispose();
    _condolencesController.dispose();
    _forumController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Same warm parchment backdrop as the splash, so the gate bounce (or the
    // millisecond-scale check) never flashes dark or half-built content.
    if (!_gateChecked) {
      return const Scaffold(backgroundColor: AppColors.cream);
    }
    return HomeShell(
      selectedTab: _controller.selectedTab,
      onTabChanged: _controller.selectTab,
      homeController: _controller,
      galleryController: _galleryController,
      wordsController: _wordsController,
      condolencesController: _condolencesController,
      forumController: _forumController,
    );
  }
}

class HomeShell extends StatefulWidget {
  final int selectedTab;
  final ValueChanged<int> onTabChanged;
  final HomeController homeController;
  final GalleryController galleryController;
  final WordsController wordsController;
  final CondolencesController condolencesController;
  final ForumController? forumController;

  const HomeShell({
    super.key,
    required this.selectedTab,
    required this.onTabChanged,
    required this.homeController,
    required this.galleryController,
    required this.wordsController,
    required this.condolencesController,
    this.forumController,
  });

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  // Tells the gallery when the user switches tabs, so its "featured"
  // glows can reset when they come back to the gallery.
  final ValueNotifier<int> _activeTab = ValueNotifier<int>(0);

  // Bumped by the top-bar `?` on the Gallery tab. The grid owns the guide's
  // measured rects, so it opens the tour itself rather than the shell.
  final ValueNotifier<int> _galleryGuideRequest = ValueNotifier<int>(0);

  // Bumped by the top-bar `?` on the Family tab. The page owns its card
  // rect, so (like the Gallery) it opens the guide itself.
  final ValueNotifier<int> _familyGuideRequest = ValueNotifier<int>(0);

  // Bumped by the top-bar `?` on the Words (Mga Salita) tab.
  final ValueNotifier<int> _wordsGuideRequest = ValueNotifier<int>(0);

  // Bumped by the top-bar `?` on the Condolences (Pakikiramay) tab.
  final ValueNotifier<int> _condolencesGuideRequest = ValueNotifier<int>(0);

  late final List<ScrollController> _controllers;
  GuideController? _guideController;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(5, (_) => ScrollController());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final guideController = context.read<GuideController>();
      _guideController = guideController;
      guideController.onStartGuide = _openTourForTabId;
      // The guide finishes through one shared path. Register each tab's main
      // vertical controller so that path can return the page to the top.
      guideController
        ..registerScrollController('home', _controllers[0])
        ..registerScrollController('gallery', _controllers[1])
        ..registerScrollController('family', _controllers[2])
        ..registerScrollController('tribute', _controllers[3])
        ..registerScrollController('favorites', _controllers[4]);
      guideController.setCurrentTab('home');
      guideController.maybeAutoStart('home');
    });
  }

  // Built fresh on every build() instead of cached once in initState, so
  // that if the parent ever swaps in new controller instances, the tab
  // bodies always point at the current ones rather than the ones captured
  // on first mount. This is cheap — these are thin wrapper widgets, and
  // IndexedStack preserves each tab's scroll position by matching widget
  // type/position, not by list identity, so rebuilding the list is safe.
  List<Widget> _buildBodies() {
    return [
      StoryPage(
        controller: _controllers[0],
        onOpenGallery: () => widget.onTabChanged(1),
        homeController: widget.homeController,
      ),
      GalleryPage(
        controller: _controllers[1],
        activeTab: _activeTab,
        guideRequests: _galleryGuideRequest,
        galleryController: widget.galleryController,
      ),
      FamilyPage(
        controller: _controllers[2],
        activeTab: _activeTab,
        guideRequests: _familyGuideRequest,
      ),
      WordsPage(
        controller: _controllers[3],
        activeTab: _activeTab,
        guideRequests: _wordsGuideRequest,
        wordsController: widget.wordsController,
      ),
      CondolencesPage(
        controller: _controllers[4],
        activeTab: _activeTab,
        guideRequests: _condolencesGuideRequest,
        condolencesController: widget.condolencesController,
        forumController: widget.forumController,
      ),
    ];
  }

  // The shared `?` in the top bar: replay the tour that belongs to the tab
  // the visitor is on. The Gallery, Family, and Words tours need their controls
  // measured, so those pages handle it; every other tab opens the homepage
  // tour.
  String _tabIdFor(int index) => switch (index) {
        0 => 'home',
        1 => 'gallery',
        2 => 'family',
        3 => 'tribute',
        4 => 'favorites',
        _ => 'home',
      };

  void _openTourForTabId(String tabId) {
    if (!mounted) return;
    switch (tabId) {
      case 'gallery':
        _galleryGuideRequest.value++;
      case 'family':
        _familyGuideRequest.value++;
      case 'tribute':
        _wordsGuideRequest.value++;
      case 'favorites':
        _condolencesGuideRequest.value++;
      case 'home':
      default:
        Navigator.of(context).push(
          fadeRoute(const GuidePage(tour: GuideTour.home), opaque: false),
        );
    }
  }

  void _openGuideForActiveTab() {
    final guideController = context.read<GuideController>();
    final tabId = _tabIdFor(widget.selectedTab);
    guideController.startManually(tabId);
    return;
  }

  @override
  void dispose() {
    _activeTab.dispose();
    _galleryGuideRequest.dispose();
    _familyGuideRequest.dispose();
    _wordsGuideRequest.dispose();
    _condolencesGuideRequest.dispose();
    final guideController = _guideController;
    if (guideController != null) {
      guideController
        ..unregisterScrollController('home', _controllers[0])
        ..unregisterScrollController('gallery', _controllers[1])
        ..unregisterScrollController('family', _controllers[2])
        ..unregisterScrollController('tribute', _controllers[3])
        ..unregisterScrollController('favorites', _controllers[4]);
    }
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant HomeShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedTab != oldWidget.selectedTab) {
      _activeTab.value = widget.selectedTab;
      final tabId = _tabIdFor(widget.selectedTab);
      // The new tab always starts at the very top, even if it was scrolled
      // down the last time it was visited.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        // Guide bookkeeping notifies its listeners, so it must run after the
        // build phase — notifying during this widget's update marks provider
        // dependents dirty mid-build.
        context.read<GuideController>()
          ..setCurrentTab(tabId)
          ..maybeAutoStart(tabId);
        final controller = _controllers[widget.selectedTab];
        if (controller.hasClients) {
          controller.jumpTo(0);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bodies = _buildBodies();
    final isDesktop = Responsive.isDesktop(context);
    final onCondolencesTab = widget.selectedTab == 4;
    // On mobile/tablet the Pakikiramay gradient runs up behind a translucent
    // top bar. On desktop the top bar carries persistent navigation across all
    // five tabs, so it stays docked solidly at the top in the main Column.
    final overlayTopBar = onCondolencesTab && !isDesktop;
    final locked = context.watch<GuideController?>()?.inputLocked ?? false;

    final topBar = _TopBar(
      selectedTab: widget.selectedTab,
      onOpenFamily: () => widget.onTabChanged(2),
      onOpenTab: widget.onTabChanged,
      onOpenGuide: _openGuideForActiveTab,
      backgroundColor: overlayTopBar
          ? AppColors.cream.withValues(alpha: 0.90)
          : null,
    );

    final shell = CallbackShortcuts(
      bindings: locked
          ? const <ShortcutActivator, VoidCallback>{}
          : <ShortcutActivator, VoidCallback>{
              const SingleActivator(LogicalKeyboardKey.digit1, alt: true): () =>
                  widget.onTabChanged(0),
              const SingleActivator(LogicalKeyboardKey.digit2, alt: true): () =>
                  widget.onTabChanged(1),
              const SingleActivator(LogicalKeyboardKey.digit3, alt: true): () =>
                  widget.onTabChanged(2),
              const SingleActivator(LogicalKeyboardKey.digit4, alt: true): () =>
                  widget.onTabChanged(3),
              const SingleActivator(LogicalKeyboardKey.digit5, alt: true): () =>
                  widget.onTabChanged(4),
            },
      child: Focus(
        autofocus: false,
        child: Scaffold(
          backgroundColor: AppColors.cream,
          body: Stack(
            children: [
              Column(
                children: [
                  if (!overlayTopBar) topBar,
                  Expanded(
                    child: Stack(
                      children: [
                        SafeArea(
                          top: false,
                          child: Container(
                            width: double.infinity,
                            color: AppColors.cream,
                            child: IndexedStack(
                              index: widget.selectedTab,
                              children: [
                                for (int i = 0; i < bodies.length; i++)
                                  // IndexedStack keeps every tab mounted, so
                                  // keep TickerMode around each tab so the
                                  // condolence candle's flame flicker pauses
                                  // when another tab is active.
                                  // Tab 0 (StoryPage) spans full width so its
                                  // hero backdrop flows edge-to-edge on
                                  // desktop while its body sections center
                                  // inside contentMaxWidth; other tabs stay
                                  // centered at contentMaxWidth here.
                                  TickerMode(
                                    key: ValueKey('tab-ticker-$i'),
                                    enabled: i == widget.selectedTab,
                                    child: _TabTransitionPane(
                                      active: i == widget.selectedTab,
                                      child: i == 0
                                          ? bodies[i]
                                          : Center(
                                              child: ConstrainedBox(
                                                constraints: BoxConstraints(
                                                  maxWidth:
                                                      Responsive.contentMaxWidth(
                                                        context,
                                                      ),
                                                ),
                                                child: bodies[i],
                                              ),
                                            ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),

                        // Subtle top-bar drop shadow cast over scrolling content.
                        if (!overlayTopBar)
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            height: 10,
                            child: IgnorePointer(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      AppColors.warmDark.withValues(
                                        alpha: 0.08,
                                      ),
                                      AppColors.warmDark.withValues(
                                        alpha: 0.02,
                                      ),
                                      Colors.transparent,
                                    ],
                                    stops: const [0.0, 0.45, 1.0],
                                  ),
                                ),
                              ),
                            ),
                          ),

                        // Docked bottom navigation on mobile & tablet;
                        // desktop moves these tabs into AppBrandBar above.
                        if (!isDesktop)
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: AppBottomNav(
                              selectedIndex: widget.selectedTab,
                              onTap: widget.onTabChanged,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              if (overlayTopBar)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: topBar,
                ),
            ],
          ),
        ),
      ),
    );

    return PopScope(
      canPop: !locked,
      child: Stack(
        fit: StackFit.expand,
        children: [
          shell,
          if (locked)
            Positioned.fill(
              child: AbsorbPointer(
                absorbing: true,
                child: Container(color: Colors.transparent),
              ),
            ),
        ],
      ),
    );
  }
}

// -- Top bar (shell chrome) --
/// Slim fixed top bar: leaf mark + brand + visitor greeting on the left,
/// language toggle + settings on the right, with a soft fading gold seam
/// underneath. Stays at the top while the hero section scrolls away.
///
/// The greeting ("Hello, {firstName}") confirms the app recognized the
/// visitor from the splash gate (SharedPreferences via [VisitorRepository]).
/// Falls back to brand-only when loading, empty, or prefs unreadable.
class _TopBar extends StatefulWidget {
  final int selectedTab;

  /// Jumps straight to the Family tab in the bottom nav. Handed to
  /// Settings so "Tingnan sa Pamilya" lands on the real tab.
  final VoidCallback onOpenFamily;

  /// Jumps to any tab in the bottom nav. Handed to Settings so the
  /// About-Us rows land on their real tabs.
  final ValueChanged<int> onOpenTab;

  /// Replays the tour for whichever tab is active. Resolved by the shell
  /// because the Gallery's tour is opened by the grid that measures it.
  final VoidCallback onOpenGuide;

  /// Optional translucent fill used by the Pakikiramay tab so the fixed
  /// gradient shows through. Null keeps the default cream bar.
  final Color? backgroundColor;

  final bool showBottomBorder;

  const _TopBar({
    required this.selectedTab,
    required this.onOpenFamily,
    required this.onOpenTab,
    required this.onOpenGuide,
    this.backgroundColor,
    this.showBottomBorder = true,
  });

  @override
  State<_TopBar> createState() => _TopBarState();
}

class _TopBarState extends State<_TopBar> {
  final VisitorRepository _visitorRepo = const VisitorRepository();

  /// Null = still loading, '' = no visitor, otherwise first name.
  String? _firstName;

  @override
  void initState() {
    super.initState();
    _loadVisitor();
  }

  Future<void> _loadVisitor() async {
    String first = '';

    try {
      // No timeout here: SharedPreferences is local and fast, and a
      // timeout Timer breaks widget tests (fake_async pending-timer
      // assertion). Prefs unreadable still falls back to brand-only.
      final full = await _visitorRepo.localName();
      first = VisitorRepository.firstName(full);
    } catch (_) {
      // Prefs unreadable — stay brand-only. Never blocks the bar.
      first = '';
    }
    if (!mounted) return;
    setState(() => _firstName = first);
  }

  void _handleHomeTap() {
    final guide = context.read<GuideController?>();
    if (guide != null && (guide.inputLocked || guide.isGuideOpen)) return;

    final nav = Navigator.of(context);
    if (nav.canPop()) {
      nav.popUntil((route) => route.isFirst);
    }
    if (widget.selectedTab != 0) {
      widget.onOpenTab(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final first = _firstName ?? '';
    final greeting = first.isNotEmpty
        ? lang.t('header_greeting', {'name': first})
        : null;

    final homeLabel = lang.t('nav_home');
    final homeTooltip = homeLabel == 'Home'
        ? 'Go to Home'
        : (homeLabel == 'Harong' ? 'Magduman sa Harong' : 'Pumunta sa Tahanan');

    return AppBrandBar(
      backgroundColor: widget.backgroundColor,
      showBottomBorder: widget.showBottomBorder,
      greeting: greeting,
      helpTooltip: lang.t('guide_help_tooltip'),
      settingsTooltip: lang.t('settings_title'),
      onHelpTap: widget.onOpenGuide,
      onHomeTap: _handleHomeTap,
      homeTooltip: homeTooltip,
      selectedNavIndex: widget.selectedTab,
      onNavTap: widget.onOpenTab,
      onSettingsTap: () {
        Navigator.of(context).push(
          fadeRoute(
            SettingsPage(
              onViewFamily: widget.onOpenFamily,
              onOpenTab: widget.onOpenTab,
            ),
          ),
        );
      },
    );
  }
}

