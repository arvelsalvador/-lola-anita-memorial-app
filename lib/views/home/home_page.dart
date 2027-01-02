import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:nanay_anita/core/constants/app_constants.dart';
import 'package:nanay_anita/core/constants/app_routes.dart';
import 'package:nanay_anita/core/theme/app_design_tokens.dart';
import 'package:nanay_anita/core/utils/image_decode.dart';
import 'package:nanay_anita/core/localization/language_provider.dart';
import 'package:nanay_anita/core/utils/motion.dart';
import 'package:nanay_anita/core/utils/navigation.dart';
import 'package:nanay_anita/core/ui/responsive.dart';
import 'package:nanay_anita/controllers/guide_controller.dart';
import 'package:nanay_anita/controllers/gallery_controller.dart';
import 'package:nanay_anita/controllers/home_controller.dart';
import 'package:nanay_anita/controllers/install_prompt_controller.dart';

import 'package:nanay_anita/controllers/words_controller.dart';
import 'package:nanay_anita/controllers/condolences_controller.dart';
import 'package:nanay_anita/models/home_model.dart';
import 'package:nanay_anita/views/family/family_page.dart';
import 'package:nanay_anita/views/condolences/condolences_page.dart';
import 'package:nanay_anita/views/gallery/gallery_page.dart';
import 'package:nanay_anita/views/settings/settings_page.dart';
import 'package:nanay_anita/views/words/words_page.dart';
import 'package:nanay_anita/widgets/app_bottom_nav.dart';
import 'package:nanay_anita/widgets/app_vector_icons.dart';
import 'package:nanay_anita/widgets/balanced_justify_text.dart';

import 'package:nanay_anita/widgets/app_brand_bar.dart';
import 'package:nanay_anita/widgets/ornament_divider.dart';
import 'package:nanay_anita/widgets/page_entrance_beat.dart';
import 'package:nanay_anita/widgets/pressable_scale.dart';
import 'package:nanay_anita/widgets/reveal_on_appear.dart';
import 'package:nanay_anita/widgets/section_label.dart';
import 'package:nanay_anita/widgets/install_app_dialog.dart';
import 'package:nanay_anita/data/visitors/visitor_repository.dart';

import 'package:nanay_anita/views/guide/guide_page.dart';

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
  // Composition root: HomeController is needed immediately for the initial
  // tab, while secondary tab controllers are created lazily on first visit
  // (Provider equivalent of lazy binding) so unused tabs allocate nothing.
  final HomeController _controller = HomeController();
  GalleryController? _galleryController;
  WordsController? _wordsController;
  CondolencesController? _condolencesController;

  GalleryController _ensureGalleryController() =>
      _galleryController ??= GalleryController();

  WordsController _ensureWordsController() =>
      _wordsController ??= WordsController();

  CondolencesController _ensureCondolencesController() =>
      _condolencesController ??= CondolencesController();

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
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        unawaited(showInstallPromptIfEligible(context));
      });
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
    _galleryController?.dispose();
    _wordsController?.dispose();
    _condolencesController?.dispose();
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
      galleryControllerBuilder: _ensureGalleryController,
      wordsControllerBuilder: _ensureWordsController,
      condolencesControllerBuilder: _ensureCondolencesController,
    );
  }
}

class HomeShell extends StatefulWidget {
  final int selectedTab;
  final ValueChanged<int> onTabChanged;
  final HomeController homeController;
  final GalleryController? galleryController;
  final WordsController? wordsController;
  final CondolencesController? condolencesController;
  final GalleryController Function()? galleryControllerBuilder;
  final WordsController Function()? wordsControllerBuilder;
  final CondolencesController Function()? condolencesControllerBuilder;

  const HomeShell({
    super.key,
    required this.selectedTab,
    required this.onTabChanged,
    required this.homeController,
    this.galleryController,
    this.wordsController,
    this.condolencesController,
    this.galleryControllerBuilder,
    this.wordsControllerBuilder,
    this.condolencesControllerBuilder,
  }) : assert(
         galleryController != null || galleryControllerBuilder != null,
         'Provide galleryController or galleryControllerBuilder',
       ),
       assert(
         wordsController != null || wordsControllerBuilder != null,
         'Provide wordsController or wordsControllerBuilder',
       ),
       assert(
         condolencesController != null || condolencesControllerBuilder != null,
         'Provide condolencesController or condolencesControllerBuilder',
       );

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with TickerProviderStateMixin {
  // Runs once after splash to animate the persistent top bar & bottom nav.
  late final AnimationController _chromeEntranceController;
  // Per-tab entrance controllers so every page plays the same choreographed
  // in-animation whenever it is opened (with no transition animation).
  final List<AnimationController?> _tabEntranceControllers = List.filled(
    5,
    null,
  );
  // Tells the gallery when the user switches tabs, so its "featured"
  // glows can reset when they come back to the gallery.
  final ValueNotifier<int> _activeTab = ValueNotifier<int>(0);
  // Lets fixed chrome temporarily skip backdrop blur while a page scrolls.
  final ValueNotifier<bool> _isScrolling = ValueNotifier<bool>(false);

  // Lazily created per-tab guide request notifiers and scroll controllers so
  // unvisited tabs allocate nothing before they mount.
  final List<ValueNotifier<int>?> _tabGuideRequests = List.filled(5, null);
  final List<ScrollController?> _controllers = List.filled(5, null);

  /// Tabs currently mounted in [_AnimatedTabStack] (active tab plus tabs
  /// preloaded offstage in the background so switching to them is instant).
  late final Set<int> _mountedTabs = {widget.selectedTab};

  /// Tabs the visitor has actually clicked/visited. Each tab plays its
  /// choreographed entrance animation only on its first visit.
  late final Set<int> _visitedTabs = {widget.selectedTab};

  Timer? _preloadTimer;
  final List<int> _preloadQueue = [];
  GuideController? _guideController;

  Duration get _entranceDuration => animationsDisabled()
      ? AppMotion.reducedFade
      : const Duration(milliseconds: 850);

  Duration get _tabSwitchEntranceDuration => animationsDisabled()
      ? AppMotion.reducedFade
      : const Duration(milliseconds: 520);

  AnimationController _ensureTabEntrance(int index) {
    final existing = _tabEntranceControllers[index];
    if (existing != null) return existing;
    final ctrl = AnimationController(
      vsync: this,
      duration: index == 0 ? _entranceDuration : _tabSwitchEntranceDuration,
    );
    _tabEntranceControllers[index] = ctrl;
    return ctrl;
  }

  ScrollController _ensureScrollController(int index) {
    final existing = _controllers[index];
    if (existing != null) return existing;
    final ctrl = ScrollController();
    _controllers[index] = ctrl;
    _guideController?.registerScrollController(_tabIdFor(index), ctrl);
    return ctrl;
  }

  ValueNotifier<int> _ensureGuideRequest(int index) =>
      _tabGuideRequests[index] ??= ValueNotifier<int>(0);

  void _selectTabFromKeyboard(int index) {
    widget.onTabChanged(index);
  }

  void _selectTabInteractive(int index) {
    widget.onTabChanged(index);
  }

  void _scheduleTabPreload() {
    _preloadTimer?.cancel();
    _preloadQueue
      ..clear()
      ..addAll([
        for (var i = 0; i < HomeController.tabCount; i++)
          if (!_mountedTabs.contains(i)) i,
      ]);
    if (_preloadQueue.isEmpty) return;
    // Let the initial page settle its first frames, then pre-mount the
    // remaining tabs one by one offstage so switching to them is instant.
    _preloadTimer = Timer(
      const Duration(milliseconds: 350),
      _mountNextPreloadTab,
    );
  }

  void _mountNextPreloadTab() {
    _preloadTimer = null;
    if (!mounted) return;
    while (_preloadQueue.isNotEmpty) {
      final next = _preloadQueue.removeAt(0);
      if (!_mountedTabs.contains(next)) {
        setState(() => _mountedTabs.add(next));
        break;
      }
    }
    if (_preloadQueue.isNotEmpty) {
      _preloadTimer = Timer(
        const Duration(milliseconds: 180),
        _mountNextPreloadTab,
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _chromeEntranceController = AnimationController(
      vsync: this,
      duration: _entranceDuration,
    )..forward();
    _ensureTabEntrance(widget.selectedTab).forward();
    _ensureScrollController(widget.selectedTab);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final guideController = context.read<GuideController>();
      _guideController = guideController;
      guideController.onStartGuide = _openTourForTabId;
      // Register any scroll controllers already created (e.g. initial tab);
      // remaining tabs register lazily when mounted.
      for (var i = 0; i < _controllers.length; i++) {
        final ctrl = _controllers[i];
        if (ctrl != null) {
          guideController.registerScrollController(_tabIdFor(i), ctrl);
        }
      }
      guideController.setCurrentTab(_tabIdFor(widget.selectedTab));
      guideController.maybeAutoStart(_tabIdFor(widget.selectedTab));
      _scheduleTabPreload();
    });
  }

  Widget _buildTabBody(int index) {
    final entrance = _ensureTabEntrance(index);
    final scrollController = _ensureScrollController(index);
    return switch (index) {
      0 => StoryPage(
        controller: scrollController,
        onOpenGallery: () => _selectTabInteractive(1),
        homeController: widget.homeController,
        entrance: entrance,
      ),
      1 => GalleryPage(
        controller: scrollController,
        activeTab: _activeTab,
        guideRequests: _ensureGuideRequest(1),
        galleryController:
            widget.galleryController ?? widget.galleryControllerBuilder!(),
        entrance: entrance,
      ),
      2 => FamilyPage(
        controller: scrollController,
        activeTab: _activeTab,
        guideRequests: _ensureGuideRequest(2),
        entrance: entrance,
      ),
      3 => WordsPage(
        controller: scrollController,
        activeTab: _activeTab,
        guideRequests: _ensureGuideRequest(3),
        wordsController:
            widget.wordsController ?? widget.wordsControllerBuilder!(),
        entrance: entrance,
      ),
      _ => CondolencesPage(
        controller: scrollController,
        activeTab: _activeTab,
        guideRequests: _ensureGuideRequest(4),
        condolencesController:
            widget.condolencesController ??
            widget.condolencesControllerBuilder!(),
        entrance: entrance,
      ),
    };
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
        _ensureGuideRequest(1).value++;
      case 'family':
        _ensureGuideRequest(2).value++;
      case 'tribute':
        _ensureGuideRequest(3).value++;
      case 'favorites':
        _ensureGuideRequest(4).value++;
      case 'home':
      default:
        Navigator.of(
          context,
        ).push(fadeRoute(const GuidePage(tour: GuideTour.home), opaque: false));
    }
  }

  void _openGuideForActiveTab() {
    final guideController = context.read<GuideController>();
    final tabId = _tabIdFor(widget.selectedTab);
    guideController.startManually(tabId);
  }

  @override
  void dispose() {
    _preloadTimer?.cancel();
    _chromeEntranceController.dispose();
    for (final c in _tabEntranceControllers) {
      c?.dispose();
    }
    _activeTab.dispose();
    _isScrolling.dispose();
    for (final req in _tabGuideRequests) {
      req?.dispose();
    }
    final guideController = _guideController;
    for (var i = 0; i < _controllers.length; i++) {
      final controller = _controllers[i];
      if (controller != null) {
        guideController?.unregisterScrollController(_tabIdFor(i), controller);
        controller.dispose();
      }
    }
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant HomeShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedTab != oldWidget.selectedTab) {
      final targetTab = widget.selectedTab;
      _mountedTabs.add(targetTab);
      final isFirstVisit = _visitedTabs.add(targetTab);
      _activeTab.value = targetTab;
      final entrance = _ensureTabEntrance(targetTab);
      if (isFirstVisit) {
        entrance.value = 0.0;
      } else if (entrance.status != AnimationStatus.completed) {
        entrance.value = 1.0;
      }
      final tabId = _tabIdFor(targetTab);
      // Wait for Frame 1 to paint and upload the newly visible tab's GPU
      // textures at alpha 1/255 before starting the clock, so Frame 1 work
      // never causes the entrance curve to jump or flicker.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (isFirstVisit && widget.selectedTab == targetTab) {
          entrance.forward(from: 0.0);
        } else if (isFirstVisit && entrance.status != AnimationStatus.completed) {
          entrance.value = 1.0;
        }
        // Guide bookkeeping notifies its listeners, so it must run after the
        // build phase — notifying during this widget's update marks provider
        // dependents dirty mid-build.
        context.read<GuideController>()
          ..setCurrentTab(tabId)
          ..maybeAutoStart(tabId);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    _mountedTabs.add(widget.selectedTab);
    _visitedTabs.add(widget.selectedTab);
    final isDesktop = Responsive.isDesktop(context);
    final locked = context.select<GuideController?, bool>(
      (g) => g?.inputLocked ?? false,
    );

    final topBar = PageEntranceBeat(
      animation: _chromeEntranceController,
      begin: 0.08,
      end: 0.54,
      offsetY: -6,
      child: ValueListenableBuilder<bool>(
        valueListenable: _isScrolling,
        builder: (context, isScrolling, _) => _TopBar(
          selectedTab: widget.selectedTab,
          onOpenFamily: () => _selectTabInteractive(2),
          onOpenTab: _selectTabInteractive,
          onOpenGuide: _openGuideForActiveTab,
          isScrolling: isScrolling,
        ),
      ),
    );

    final shell = CallbackShortcuts(
      bindings: locked
          ? const <ShortcutActivator, VoidCallback>{}
          : <ShortcutActivator, VoidCallback>{
              const SingleActivator(LogicalKeyboardKey.digit1, alt: true): () =>
                  _selectTabFromKeyboard(0),
              const SingleActivator(LogicalKeyboardKey.digit2, alt: true): () =>
                  _selectTabFromKeyboard(1),
              const SingleActivator(LogicalKeyboardKey.digit3, alt: true): () =>
                  _selectTabFromKeyboard(2),
              const SingleActivator(LogicalKeyboardKey.digit4, alt: true): () =>
                  _selectTabFromKeyboard(3),
              const SingleActivator(LogicalKeyboardKey.digit5, alt: true): () =>
                  _selectTabFromKeyboard(4),
            },
      child: Focus(
        autofocus: false,
        child: Scaffold(
          backgroundColor: AppColors.cream,
          body: Stack(
            children: [
              Column(
                children: [
                  SizedBox(
                    height:
                        MediaQuery.paddingOf(context).top +
                        AppBrandBar.barHeightFor(context),
                  ),
                  Expanded(
                    child: Stack(
                      children: [
                        SafeArea(
                          top: false,
                          child: Container(
                            width: double.infinity,
                            color: AppColors.cream,
                            child: NotificationListener<ScrollNotification>(
                              onNotification: (notification) {
                                if (notification.depth != 0) return false;
                                if (notification is ScrollStartNotification ||
                                    notification is ScrollUpdateNotification) {
                                  if (!_isScrolling.value) {
                                    _isScrolling.value = true;
                                  }
                                } else if (notification
                                    is ScrollEndNotification) {
                                  if (_isScrolling.value) {
                                    _isScrolling.value = false;
                                  }
                                }
                                return false;
                              },
                              child: _AnimatedTabStack(
                                selectedIndex: widget.selectedTab,
                                tabCount: 5,
                                visitedTabs: _mountedTabs,
                                onTabHidden: (i) {
                                  final c = _controllers[i];
                                  if (c != null && c.hasClients && c.offset != 0) {
                                    c.jumpTo(0);
                                  }
                                },
                                itemBuilder: (i) => i == 0
                                    ? _buildTabBody(i)
                                    : Center(
                                        child: ConstrainedBox(
                                          constraints: BoxConstraints(
                                            maxWidth:
                                                Responsive.contentMaxWidth(
                                                  context,
                                                ),
                                          ),
                                          child: _buildTabBody(i),
                                        ),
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
                            child: PageEntranceBeat(
                              animation: _chromeEntranceController,
                              begin: 0.10,
                              end: 0.56,
                              offsetY: 6,
                              child: ValueListenableBuilder<bool>(
                                valueListenable: _isScrolling,
                                builder: (context, isScrolling, _) =>
                                    AppBottomNav(
                                      selectedIndex: widget.selectedTab,
                                      onTap: _selectTabInteractive,
                                      isScrolling: isScrolling,
                                    ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              Positioned(top: 0, left: 0, right: 0, child: topBar),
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
  final bool isScrolling;

  /// Jumps straight to the Family tab in the bottom nav. Handed to
  /// Settings so "Tingnan sa Pamilya" lands on the real tab.
  final VoidCallback onOpenFamily;

  /// Jumps to any tab in the bottom nav. Handed to Settings so the
  /// About-Us rows land on their real tabs.
  final ValueChanged<int> onOpenTab;

  /// Replays the tour for whichever tab is active. Resolved by the shell
  /// because the Gallery's tour is opened by the grid that measures it.
  final VoidCallback onOpenGuide;

  const _TopBar({
    required this.selectedTab,
    required this.isScrolling,
    required this.onOpenFamily,
    required this.onOpenTab,
    required this.onOpenGuide,
  });

  @override
  State<_TopBar> createState() => _TopBarState();
}

class _TopBarState extends State<_TopBar> {
  final VisitorRepository _visitorRepo = const VisitorRepository();

  /// Null = still loading, '' = no visitor, otherwise first name.
  /// Seeded synchronously from [VisitorRepository.cachedFirstName] so the top
  /// bar never jumps from 1-line to 2-line mid-entrance after the splash gate.
  String? _firstName = VisitorRepository.cachedFirstName;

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
    if (!mounted || first == _firstName) return;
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
      greeting: greeting,
      helpTooltip: lang.t('guide_help_tooltip'),
      settingsTooltip: lang.t('settings_title'),
      onHelpTap: widget.onOpenGuide,
      onHomeTap: _handleHomeTap,
      homeTooltip: homeTooltip,
      selectedNavIndex: widget.selectedTab,
      onNavTap: widget.onOpenTab,
      floatingHomeStyle: true,
      isScrolling: widget.isScrolling,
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
