import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import 'package:nita/models/home_model.dart';
import 'package:nita/views/family/family_page.dart';
import 'package:nita/views/condolences/condolences_page.dart';
import 'package:nita/views/gallery/gallery_page.dart';
import 'package:nita/views/settings/settings_page.dart';
import 'package:nita/views/words/words_page.dart';
import 'package:nita/widgets/app_bottom_nav.dart';
import 'package:nita/widgets/app_vector_icons.dart';
import 'package:nita/widgets/balanced_justify_text.dart';

import 'package:nita/widgets/app_brand_bar.dart';
import 'package:nita/widgets/ornament_divider.dart';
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
    _galleryController.dispose();
    _wordsController.dispose();
    _condolencesController.dispose();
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

  const HomeShell({
    super.key,
    required this.selectedTab,
    required this.onTabChanged,
    required this.homeController,
    required this.galleryController,
    required this.wordsController,
    required this.condolencesController,
  });

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell>
    with SingleTickerProviderStateMixin {
  // Single shared timeline driving the homepage's post-splash entrance wave
  // (chrome, hero medallion, hero typography, and above-the-fold story card).
  late final AnimationController _entranceController;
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
  late final Set<int> _visitedTabs = {widget.selectedTab};
  GuideController? _guideController;
  bool _instantNextTabSwitch = false;

  void _selectTabFromKeyboard(int index) {
    _instantNextTabSwitch = true;
    widget.onTabChanged(index);
  }

  void _selectTabInteractive(int index) {
    _instantNextTabSwitch = false;
    widget.onTabChanged(index);
  }

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: animationsDisabled()
          ? AppMotion.reducedFade
          : AppMotion.homeEntrance,
    )..forward();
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

  Widget _buildTabBody(int index) {
    return switch (index) {
      0 => StoryPage(
        controller: _controllers[0],
        onOpenGallery: () => _selectTabInteractive(1),
        homeController: widget.homeController,
        entrance: _entranceController,
      ),
      1 => GalleryPage(
        controller: _controllers[1],
        activeTab: _activeTab,
        guideRequests: _galleryGuideRequest,
        galleryController: widget.galleryController,
      ),
      2 => FamilyPage(
        controller: _controllers[2],
        activeTab: _activeTab,
        guideRequests: _familyGuideRequest,
      ),
      3 => WordsPage(
        controller: _controllers[3],
        activeTab: _activeTab,
        guideRequests: _wordsGuideRequest,
        wordsController: widget.wordsController,
      ),
      _ => CondolencesPage(
        controller: _controllers[4],
        activeTab: _activeTab,
        guideRequests: _condolencesGuideRequest,
        condolencesController: widget.condolencesController,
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
  }

  @override
  void dispose() {
    _entranceController.dispose();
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
      _visitedTabs.add(widget.selectedTab);
      _activeTab.value = widget.selectedTab;
      final tabId = _tabIdFor(widget.selectedTab);
      // The new tab always starts at the very top: each tab's scroll is reset
      // while it is hidden (see `_AnimatedTabStack.onTabHidden`), so there's
      // no visible jump on the first frame of the transition.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _instantNextTabSwitch = false;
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
    _visitedTabs.add(widget.selectedTab);
    final isDesktop = Responsive.isDesktop(context);
    final onCondolencesTab = widget.selectedTab == 4;
    // On mobile/tablet the Pakikiramay gradient runs up behind a translucent
    // top bar. On desktop the top bar carries persistent navigation across all
    // five tabs, so it stays docked solidly at the top in the main Column.
    final overlayTopBar = onCondolencesTab && !isDesktop;
    final locked = context.watch<GuideController?>()?.inputLocked ?? false;

    final topBar = _HomeEntranceBeat(
      animation: _entranceController,
      begin: 0.08,
      end: 0.54,
      offsetY: -6,
      child: _TopBar(
        selectedTab: widget.selectedTab,
        onOpenFamily: () => _selectTabInteractive(2),
        onOpenTab: _selectTabInteractive,
        onOpenGuide: _openGuideForActiveTab,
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
                  if (!overlayTopBar)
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
                            child: _AnimatedTabStack(
                              selectedIndex: widget.selectedTab,
                              tabCount: 5,
                              visitedTabs: _visitedTabs,
                              instant: _instantNextTabSwitch,
                              onTabHidden: (i) {
                                final c = _controllers[i];
                                if (c.hasClients && c.offset != 0) {
                                  c.jumpTo(0);
                                }
                              },
                              itemBuilder: (i) => i == 0
                                  ? _buildTabBody(i)
                                  : Center(
                                      child: ConstrainedBox(
                                        constraints: BoxConstraints(
                                          maxWidth: Responsive.contentMaxWidth(
                                            context,
                                          ),
                                        ),
                                        child: _buildTabBody(i),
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
                            child: _HomeEntranceBeat(
                              animation: _entranceController,
                              begin: 0.10,
                              end: 0.56,
                              offsetY: 6,
                              child: AppBottomNav(
                                selectedIndex: widget.selectedTab,
                                onTap: _selectTabInteractive,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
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

  const _TopBar({
    required this.selectedTab,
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

