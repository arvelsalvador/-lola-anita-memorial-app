import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nita/controllers/condolences_controller.dart';
import 'package:nita/controllers/guide_controller.dart';
import 'package:nita/core/constants/app_constants.dart';
import 'package:nita/core/localization/language_provider.dart';
import 'package:nita/core/ui/responsive.dart';
import 'package:nita/core/utils/navigation.dart';
import 'package:nita/data/guide/guide_repository.dart';
import 'package:nita/views/condolences/candle_section.dart';
import 'package:nita/views/guide/guide_page.dart';
import 'package:nita/widgets/app_brand_bar.dart';
import 'package:nita/widgets/reveal_on_appear.dart';

/// The Pakikiramay (condolences) tab: the visitor lights a virtual candle
/// in Nanay's memory and leaves a private condolence message for the family.
class CondolencesPage extends StatefulWidget {
  final ScrollController? controller;

  /// Reports the active tab index from the home shell, so the guide knows
  /// when the Condolences tab (4) is actually open.
  final ValueNotifier<int>? activeTab;

  /// Bumped by the shell's top-bar `?` to replay the Condolences guide.
  final ValueListenable<int>? guideRequests;

  /// Candle controller, owned by the home shell (composition root)
  /// and injected here.
  final CondolencesController condolencesController;

  const CondolencesPage({
    super.key,
    this.controller,
    this.activeTab,
    this.guideRequests,
    required this.condolencesController,
  });

  @override
  State<CondolencesPage> createState() => _CondolencesPageState();
}

class _CondolencesPageState extends State<CondolencesPage> {
  static const int _condolencesTab = 4;

  final GlobalKey _privateMessageKey = GlobalKey();
  final ValueNotifier<Rect?> _privateMessageRect = ValueNotifier<Rect?>(null);

  bool _guideCheckStarted = false;
  bool _guideOpen = false;
  bool _measureScheduled = false;

  @override
  void initState() {
    super.initState();
    widget.controller?.addListener(_onPageScrolled);
    widget.activeTab?.addListener(_onActiveTabChanged);
    widget.guideRequests?.addListener(_onGuideRequested);
  }

  @override
  void didUpdateWidget(covariant CondolencesPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.controller, widget.controller)) {
      oldWidget.controller?.removeListener(_onPageScrolled);
      widget.controller?.addListener(_onPageScrolled);
    }
    if (!identical(oldWidget.activeTab, widget.activeTab)) {
      oldWidget.activeTab?.removeListener(_onActiveTabChanged);
      widget.activeTab?.addListener(_onActiveTabChanged);
    }
    if (!identical(oldWidget.guideRequests, widget.guideRequests)) {
      oldWidget.guideRequests?.removeListener(_onGuideRequested);
      widget.guideRequests?.addListener(_onGuideRequested);
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onPageScrolled);
    widget.activeTab?.removeListener(_onActiveTabChanged);
    widget.guideRequests?.removeListener(_onGuideRequested);
    _privateMessageRect.dispose();
    super.dispose();
  }

  void _onPageScrolled() {
    if (!_guideOpen || _measureScheduled) return;
    _measureScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measureScheduled = false;
      if (!mounted || !_guideOpen) return;
      _updateActiveGuideRects();
    });
  }

  void _updateActiveGuideRects() {
    final pm = _privateMessageRectOnScreen();
    if (pm != _privateMessageRect.value) _privateMessageRect.value = pm;
  }

  void _onActiveTabChanged() {
    if (widget.activeTab?.value == _condolencesTab) {
      // Managed by GuideController.
    }
  }

  void _onGuideRequested() => _maybeShowCondolencesGuide(replay: true);

  void _maybeShowCondolencesGuide({bool replay = false}) {
    if (_guideOpen) return;
    if (!replay && _guideCheckStarted) return;
    if (widget.activeTab?.value != _condolencesTab) return;
    _guideCheckStarted = true;

    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _openCondolencesGuide(replay: replay),
    );
    WidgetsBinding.instance.scheduleFrame();
  }

  Rect? _rectOnScreen(GlobalKey key) {
    final box = key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    final topLeft = box.localToGlobal(Offset.zero);
    final rect = topLeft & box.size;
    final screen = Offset.zero & MediaQuery.sizeOf(context);
    if (rect.bottom <= 0 || rect.top >= screen.height) return null;
    return rect;
  }

  Future<void> _revealPrivateMessage() async {
    final ctx = _privateMessageKey.currentContext;
    if (ctx != null && ctx.mounted) {
      await Scrollable.ensureVisible(
        ctx,
        alignment: 0.1,
        duration: Duration.zero,
      );
      await WidgetsBinding.instance.endOfFrame;
    }
    if (!mounted) return;
    _privateMessageRect.value = _privateMessageRectOnScreen();
  }

  Rect? _privateMessageRectOnScreen() {
    final raw = _rectOnScreen(_privateMessageKey);
    if (raw == null) return null;
    return Rect.fromLTRB(
      raw.left - 8,
      raw.top - 5,
      raw.right + 8,
      raw.bottom + 5,
    );
  }

  Future<void> _openCondolencesGuide({bool replay = false}) async {
    if (!mounted || _guideOpen || widget.activeTab?.value != _condolencesTab) {
      return;
    }

    if (!replay) {
      final seen = await const GuideRepository.condolences().hasSeen();
      if (!mounted || seen || widget.activeTab?.value != _condolencesTab) return;
    }

    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) {
      if (!replay) _guideCheckStarted = false;
      return;
    }

    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || _guideOpen || widget.activeTab?.value != _condolencesTab) {
      return;
    }

    final target = _privateMessageKey.currentContext;
    if (target != null && target.mounted) {
      final onScreen = _privateMessageRectOnScreen();
      if (onScreen == null ||
          onScreen.bottom > MediaQuery.sizeOf(context).height - 100) {
        await Scrollable.ensureVisible(
          target,
          alignment: 0.1,
          duration: Duration.zero,
        );
        await WidgetsBinding.instance.endOfFrame;
        if (!mounted ||
            _guideOpen ||
            widget.activeTab?.value != _condolencesTab) {
          return;
        }
      }
    } else {
      final scrollController = widget.controller;
      if (scrollController != null &&
          scrollController.hasClients &&
          scrollController.position.pixels > 0) {
        scrollController.jumpTo(0);
        await WidgetsBinding.instance.endOfFrame;
        if (!mounted ||
            _guideOpen ||
            widget.activeTab?.value != _condolencesTab) {
          return;
        }
      }
    }

    var rect = _privateMessageRectOnScreen();
    for (var i = 0; i < 6 && rect == null; i++) {
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted || _guideOpen || widget.activeTab?.value != _condolencesTab) {
        return;
      }
      rect = _privateMessageRectOnScreen();
    }
    _privateMessageRect.value = rect;

    _guideOpen = true;
    if (!mounted) return;
    Navigator.of(context)
        .push(
          fadeRoute(
            GuidePage(
              tour: GuideTour.condolences,
              condolencesPrivateMessageRect: _privateMessageRect,
              onCondolencesPrivateMessageShown: _revealPrivateMessage,
            ),
            opaque: false,
          ),
        )
        .then((_) {
          if (!mounted) return;
          _guideOpen = false;
        });
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final locked = context.watch<GuideController?>()?.inputLocked ?? false;
    final isDesktop = Responsive.isDesktop(context);
    final topBarHeight = isDesktop
        ? 0.0
        : MediaQuery.paddingOf(context).top + AppBrandBar.barHeightFor(context);

    return CustomScrollView(
      controller: widget.controller,
      primary: false,
      physics: locked
          ? const NeverScrollableScrollPhysics()
          : const AlwaysScrollableScrollPhysics(),
      slivers: isDesktop
          ? [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  32,
                  24,
                  32,
                  Responsive.bottomNavClearance(context),
                ),
                sliver: SliverToBoxAdapter(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: RevealOnAppear(
                        id: 'condolences-hero',
                        index: 0,
                        child: _PakikiramayHeroContainer(
                          topPadding: 8,
                          roundedAll: true,
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  24,
                                  20,
                                  24,
                                  14,
                                ),
                                child: _PakikiramayHeader(
                                  title: lang.t('nav_condolences'),
                                  subtitle: lang.t('condolences_subtitle'),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                ),
                                child: CandleSection(
                                  condolencesController:
                                      widget.condolencesController,
                                  privateMessageKey: _privateMessageKey,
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
            ]
          : [
              SliverToBoxAdapter(
                child: RevealOnAppear(
                  id: 'condolences-hero',
                  index: 0,
                  child: _PakikiramayHeroContainer(
                    topPadding: topBarHeight,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                          child: _PakikiramayHeader(
                            title: lang.t('nav_condolences'),
                            subtitle: lang.t('condolences_subtitle'),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: CandleSection(
                            condolencesController:
                                widget.condolencesController,
                            privateMessageKey: _privateMessageKey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.only(
                  bottom: Responsive.bottomNavClearance(context) + 24,
                ),
                sliver: const SliverToBoxAdapter(child: SizedBox.shrink()),
              ),
            ],
    );
  }
}

class _PakikiramayHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const _PakikiramayHeader({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 28,
              height: 1.1,
              letterSpacing: -0.4,
              fontWeight: FontWeight.w700,
              color: AppColors.warmDark,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 13.5,
            fontWeight: FontWeight.w400,
            height: 1.35,
            color: AppColors.muted,
          ),
        ),
      ],
    );
  }
}

class _PakikiramayHeroContainer extends StatelessWidget {
  final double topPadding;
  final Widget child;
  final bool roundedAll;

  const _PakikiramayHeroContainer({
    required this.topPadding,
    required this.child,
    this.roundedAll = false,
  });

  @override
  Widget build(BuildContext context) {
    final radius = roundedAll
        ? BorderRadius.circular(24)
        : const BorderRadius.vertical(bottom: Radius.circular(28));

    return Container(
      decoration: BoxDecoration(
        color: roundedAll ? AppColors.parchment : AppColors.cream,
        borderRadius: radius,
        border: roundedAll
            ? Border.all(
                color: AppColors.border,
                width: 1.0,
              )
            : null,
        boxShadow: roundedAll
            ? [
                BoxShadow(
                  color: AppColors.warmDark.withValues(alpha: 0.06),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Padding(
        padding: EdgeInsets.only(
          top: topPadding,
          bottom: roundedAll ? 24 : 8,
        ),
        child: child,
      ),
    );
  }
}
