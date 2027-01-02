import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nanay_anita/controllers/condolences_controller.dart';
import 'package:nanay_anita/controllers/guide_controller.dart';
import 'package:nanay_anita/core/constants/app_constants.dart';
import 'package:nanay_anita/core/localization/language_provider.dart';
import 'package:nanay_anita/core/theme/app_design_tokens.dart';
import 'package:nanay_anita/core/ui/responsive.dart';
import 'package:nanay_anita/core/utils/navigation.dart';
import 'package:nanay_anita/data/guide/guide_repository.dart';
import 'package:nanay_anita/views/condolences/candle_section.dart';
import 'package:nanay_anita/views/guide/guide_page.dart';
import 'package:nanay_anita/widgets/page_entrance_beat.dart';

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

  /// Optional shared page entrance animation driven by the home shell.
  final Animation<double>? entrance;

  const CondolencesPage({
    super.key,
    this.controller,
    this.activeTab,
    this.guideRequests,
    required this.condolencesController,
    this.entrance,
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
    widget.guideRequests?.addListener(_onGuideRequested);
  }

  @override
  void didUpdateWidget(covariant CondolencesPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.controller, widget.controller)) {
      oldWidget.controller?.removeListener(_onPageScrolled);
      widget.controller?.addListener(_onPageScrolled);
    }
    if (!identical(oldWidget.guideRequests, widget.guideRequests)) {
      oldWidget.guideRequests?.removeListener(_onGuideRequested);
      widget.guideRequests?.addListener(_onGuideRequested);
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onPageScrolled);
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
      if (!mounted || seen || widget.activeTab?.value != _condolencesTab)
        return;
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
      if (!mounted ||
          _guideOpen ||
          widget.activeTab?.value != _condolencesTab) {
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
    final locked = context.select<GuideController?, bool>(
      (g) => g?.inputLocked ?? false,
    );
    final isDesktop = Responsive.isDesktop(context);
    final hPad = Responsive.horizontalPadding(context);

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
                  hPad,
                  28,
                  hPad,
                  Responsive.bottomNavClearance(context),
                ),
                sliver: SliverToBoxAdapter(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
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
                              child: PageEntranceBeat(
                                animation: widget.entrance,
                                begin: 0.06,
                                end: 0.64,
                                offsetY: 24,
                                beginScale: 0.96,
                                child: _PakikiramayHeader(
                                  title: lang.t('nav_condolences'),
                                  subtitle: lang.t('condolences_subtitle'),
                                ),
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
                                entrance: widget.entrance,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ]
          : [
              SliverToBoxAdapter(
                child: _PakikiramayHeroContainer(
                  topPadding: 0,
                  child: Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(hPad, 22, hPad, 16),
                        child: PageEntranceBeat(
                          animation: widget.entrance,
                          begin: 0.06,
                          end: 0.64,
                          offsetY: 24,
                          beginScale: 0.96,
                          child: _PakikiramayHeader(
                            title: lang.t('nav_condolences'),
                            subtitle: lang.t('condolences_subtitle'),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: hPad),
                        child: CandleSection(
                          condolencesController: widget.condolencesController,
                          privateMessageKey: _privateMessageKey,
                          entrance: widget.entrance,
                        ),
                      ),
                    ],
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
    final isDesktop = Responsive.isDesktop(context);
    return Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'PlayfairDisplay',
              fontSize: isDesktop ? 36 : 31,
              height: 1.08,
              letterSpacing: -0.5,
              fontWeight: FontWeight.w600,
              color: AppColors.warmDeep,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            fontWeight: FontWeight.w400,
            height: 1.5,
            color: AppColors.warmMid,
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
      decoration: roundedAll
          ? AppDecorations.card(radius: 24)
          : BoxDecoration(
              color: AppColors.cream,
              borderRadius: radius,
            ),
      child: Padding(
        padding: EdgeInsets.only(top: topPadding, bottom: roundedAll ? 24 : 8),
        child: child,
      ),
    );
  }
}
