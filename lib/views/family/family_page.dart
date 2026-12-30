// Family tab — restyled to match the "Pamilya" screenshot layout:
// header -> stats card -> search bar -> filter chips -> centered root
// member -> horizontally-scrolling branch groups -> view-full-tree button
// -> footer note.
//
// IMPORTANT: this reuses your existing architecture as-is —
// FamilyController, FamilyModel/FamilyGroup/FamilyMember, LanguageProvider,
// AppColors, and your shared widgets (OrnamentalCard, GradientAvatar,
// TagChip, Dot, OrnamentDivider, DisplayUtils.initialsOf). I only used
// AppColors tokens that were already present in your original file
// (gold, rose, warmDark, warmMid, textDark, muted, roseLight, roseDeep) —
// I have not seen app_constants.dart, so I didn't invent new ones.
//
// New lang keys this file expects (add these to your LanguageProvider's
// translation maps — they didn't exist in your original file):
//   family_filter_all            e.g. "Lahat"
//   family_filter_direct         e.g. "Direktang pamilya"
//   family_filter_apo            e.g. "Mga Apo"
//   family_view_full_tree        e.g. "Tingnan ang buong family tree"
//   family_footer_note           e.g. "Ang mga miyembro ng pamilya ay
//                                       maaaring ikonekta sa mga alaala."
library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data' show Float32List;
import 'dart:ui' show PointMode;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:nanay_anita/core/constants/app_constants.dart';
import 'package:nanay_anita/core/ui/responsive.dart';
import 'package:nanay_anita/core/utils/image_decode.dart';
import 'package:nanay_anita/core/utils/motion.dart';
import 'package:nanay_anita/core/localization/language_provider.dart';
import 'package:nanay_anita/core/utils/navigation.dart';
import 'package:nanay_anita/core/utils/display_utils.dart';
import 'package:nanay_anita/controllers/family_controller.dart';
import 'package:nanay_anita/controllers/guide_controller.dart';
import 'package:nanay_anita/data/guide/guide_repository.dart';
import 'package:nanay_anita/models/family_model.dart';
import 'package:nanay_anita/views/guide/guide_page.dart';
import 'package:nanay_anita/widgets/app_vector_icons.dart';
import 'package:nanay_anita/widgets/ornamental_card.dart';
import 'package:nanay_anita/widgets/page_entrance_beat.dart';
import 'package:nanay_anita/widgets/pressable_scale.dart';

part 'family_search_bar.dart';
part 'family_cards.dart';
part 'family_member_viewer.dart';
part 'family_tree_view.dart';

/// Returns a translated label when available, otherwise a readable Filipino
/// fallback. This keeps the screen usable before new locale keys are added.
String _familyText(
  LanguageProvider lang,
  String key,
  String fallback, [
  Map<String, String>? values,
]) {
  final translated = lang.t(key, values);
  return translated == key ? fallback : translated;
}

// Pastel palette used for grandchildren who don't have a photo yet.
// Each entry is {background, text} — we cycle through these by index so
// consecutive "no-photo" cards don't repeat the same color, just like
// the LD / JD / BD circles in your screenshot.
const List<Color> _apoAvatarBg = [
  AppColors.tintLavender, // lavender
  AppColors.tintMint, // mint
  AppColors.tintPink, // pink
];
const List<Color> _apoAvatarText = [
  AppColors.accentPurple, // purple
  AppColors.accentGreen, // green
  AppColors.accentPink, // rose/pink
];

/// The Family tab: header, search, root member card, and each family
/// group as a horizontally-scrolling row of member cards.
///
/// Hosts the first-visit Family guide: a single stop that lights the first
/// member card and explains that tapping a member opens their details. It
/// opens once on the first visit and replays from the shared top-bar `?`.
class FamilyPage extends StatefulWidget {
  final ScrollController? controller;

  /// Reports the active tab index from the home shell, so the guide knows
  /// when the Family tab (2) is actually open. The page is mounted (inside
  /// the shell's IndexedStack) before that.
  final ValueNotifier<int>? activeTab;

  /// Bumped by the shell's top-bar `?` to replay the Family guide.
  final ValueListenable<int>? guideRequests;

  /// Optional shared page entrance animation driven by the home shell.
  final Animation<double>? entrance;

  const FamilyPage({
    super.key,
    this.controller,
    this.activeTab,
    this.guideRequests,
    this.entrance,
  });

  @override
  State<FamilyPage> createState() => _FamilyPageState();
}

class _FamilyPageState extends State<FamilyPage> {
  /// The Family tab's index in the home shell.
  static const int _familyTab = 2;

  /// Vertical room the guide bubble needs under the lit card. A card that
  /// leaves less than this below it is scrolled to the top before it is lit.
  static const double _bubbleRoom = 360;

  /// Marks the interactive tree viewport, the guide's pan/drag target.
  final GlobalKey _treeViewportKey = GlobalKey();

  /// Marks the first member card, the guide's tap-member target.
  final GlobalKey _memberKey = GlobalKey();

  /// Marks the floating +/- zoom pill, the guide's zoom target.
  final GlobalKey _zoomPillKey = GlobalKey();

  /// Allows the guide to frame the main lineage before measuring [_memberKey].
  final GlobalKey<_InteractiveFamilyTreeViewState> _treeKey =
      GlobalKey<_InteractiveFamilyTreeViewState>();

  /// Currently selected focus filter shown below the search bar.
  _TreeFocus _activeFocus = _TreeFocus.lola;

  void _handleFocusSelected(_TreeFocus focus) {
    if (_activeFocus != focus) {
      setState(() => _activeFocus = focus);
    }
    _treeKey.currentState?.focusOn(focus);
  }

  void _handleTreeFocusChanged(_TreeFocus focus) {
    if (mounted && _activeFocus != focus) {
      setState(() => _activeFocus = focus);
    }
  }

  /// Published to the guide so each stop's hole tracks the live layout.
  final ValueNotifier<Rect?> _panRect = ValueNotifier<Rect?>(null);
  final ValueNotifier<Rect?> _memberRect = ValueNotifier<Rect?>(null);
  final ValueNotifier<Rect?> _zoomRect = ValueNotifier<Rect?>(null);

  /// One-shot guard so the guide is scheduled at most once per page instance.
  bool _guideCheckStarted = false;

  /// True while the guide route is on screen.
  bool _guideOpen = false;

  /// Coalesces scroll notifications into one post-frame measure.
  bool _measureScheduled = false;

  /// Page scroll controller owned by this page when the shell did not provide
  /// one (standalone use and widget tests).
  ScrollController? _ownedController;

  ScrollController? get _pageController =>
      widget.controller ?? _ownedController;

  @override
  void initState() {
    super.initState();
    widget.guideRequests?.addListener(_onGuideRequested);
    _ownedController = widget.controller == null ? ScrollController() : null;
    _pageController?.addListener(_onPageScrolled);
  }

  @override
  void didUpdateWidget(covariant FamilyPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.guideRequests, widget.guideRequests)) {
      oldWidget.guideRequests?.removeListener(_onGuideRequested);
      widget.guideRequests?.addListener(_onGuideRequested);
    }
    if (!identical(oldWidget.controller, widget.controller)) {
      oldWidget.controller?.removeListener(_onPageScrolled);
      _ownedController?.dispose();
      _ownedController = widget.controller == null ? ScrollController() : null;
      _pageController?.addListener(_onPageScrolled);
    }
  }

  @override
  void dispose() {
    widget.guideRequests?.removeListener(_onGuideRequested);
    _pageController?.removeListener(_onPageScrolled);
    _ownedController?.dispose();
    _panRect.dispose();
    _memberRect.dispose();
    _zoomRect.dispose();
    super.dispose();
  }

  /// The top-bar `?` asked for the guide again. Unlike the first-visit path
  /// this ignores the "seen" flag — the button is an explicit request.
  void _onGuideRequested() => _maybeShowFamilyGuide(replay: true);

  void _maybeShowFamilyGuide({bool replay = false}) {
    if (_guideOpen) return;
    if (!replay && _guideCheckStarted) return;
    if (widget.activeTab?.value != _familyTab) return;
    _guideCheckStarted = true;

    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _openFamilyGuide(replay: replay),
    );
    // The notifier listener can fire outside a frame (as in tests), so make
    // sure the callback above actually gets a frame to run at.
    WidgetsBinding.instance.scheduleFrame();
  }

  Future<void> _openFamilyGuide({bool replay = false}) async {
    if (!mounted || _guideOpen || widget.activeTab?.value != _familyTab) {
      return;
    }

    if (!replay) {
      final seen = await const GuideRepository.family().hasSeen();
      if (!mounted || seen || widget.activeTab?.value != _familyTab) return;
    }

    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) {
      // Another overlay is on top (for example the homepage guide is still
      // fading out). Let the visitor re-enter the tab to try again.
      if (!replay) _guideCheckStarted = false;
      return;
    }

    // Frame the main lineage first so the target member is on screen at the
    // default zoom even if the visitor panned or switched focus before
    // replaying the guide.
    _treeKey.currentState?.resetToLineage();
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || _guideOpen || widget.activeTab?.value != _familyTab) {
      return;
    }

    // Bring the card on screen with room for the bubble under it, then
    // measure. Clearing first stops a stale hole from flashing mid-scroll.
    var target = _memberKey.currentContext;
    if (target == null || !target.mounted) {
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted || _guideOpen || widget.activeTab?.value != _familyTab) {
        return;
      }
      target = _memberKey.currentContext;
    }
    final onScreen = _memberRectOnScreen();
    final needsScroll =
        target != null &&
        target.mounted &&
        (onScreen == null || !_hasBubbleRoom(onScreen));
    _panRect.value = _panRectOnScreen();
    _memberRect.value = needsScroll ? null : onScreen;
    _zoomRect.value = _zoomRectOnScreen();
    if (needsScroll) {
      if (!target.mounted) return;
      await Scrollable.ensureVisible(
        target,
        alignment: 0.08,
        duration: Duration.zero,
      );
      if (!mounted || widget.activeTab?.value != _familyTab) return;
      _panRect.value = _panRectOnScreen();
      _memberRect.value = _memberRectOnScreen();
      _zoomRect.value = _zoomRectOnScreen();
    }

    if (!mounted) return;
    _guideOpen = true;
    Navigator.of(context)
        .push(
          fadeRoute(
            GuidePage(
              tour: GuideTour.family,
              familyPanRect: _panRect,
              familyMemberRect: _memberRect,
              familyZoomRect: _zoomRect,
            ),
            opaque: false,
          ),
        )
        .then((_) {
          if (!mounted) return;
          _guideOpen = false;
        });
    // The scroll's last layout may land after the await above; publish again
    // over the next few frames so the hole still finds the targets.
    _refreshGuideRects(attempts: 6);
  }

  /// Re-measures the guide targets after the next frame, retrying a few times
  /// while the tree or shell transition settles.
  void _refreshGuideRects({int attempts = 0}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_guideOpen) return;
      _publishGuideRects();
      if (attempts > 0) {
        _refreshGuideRects(attempts: attempts - 1);
      }
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  void _publishGuideRects() {
    final pan = _panRectOnScreen();
    if (pan != _panRect.value) _panRect.value = pan;
    final member = _memberRectOnScreen();
    if (member != _memberRect.value) _memberRect.value = member;
    final zoom = _zoomRectOnScreen();
    if (zoom != _zoomRect.value) _zoomRect.value = zoom;
  }

  /// Keeps the lit holes glued to their targets if the layout moves while
  /// the guide is open.
  void _onPageScrolled() {
    if (!_guideOpen || _measureScheduled) return;
    _measureScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measureScheduled = false;
      if (!mounted || !_guideOpen) return;
      _publishGuideRects();
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  /// Full interactive tree viewport above the bottom navigation bar so the
  /// entire pannable family tree stays lit during the drag/pan step.
  Rect? _panRectOnScreen() {
    final box =
        _treeViewportKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    final topLeft = box.localToGlobal(Offset.zero);
    final bottomRight = box.localToGlobal(box.size.bottomRight(Offset.zero));
    final viewport = Rect.fromPoints(topLeft, bottomRight);
    final screen = Offset.zero & MediaQuery.sizeOf(context);
    final bottomInset = Responsive.isDesktop(context)
        ? 16.0
        : 96.0 + MediaQuery.paddingOf(context).bottom;
    final top = (viewport.top + 6).clamp(8.0, screen.height - 120.0);
    final bottom = (viewport.bottom - bottomInset).clamp(
      top + 120.0,
      screen.height - 12.0,
    );
    return Rect.fromLTRB(
      (viewport.left + 10).clamp(8.0, screen.width - 8.0),
      top,
      (viewport.right - 10).clamp(8.0, screen.width - 8.0),
      bottom,
    );
  }

  /// The floating +/- zoom pill's global rect.
  Rect? _zoomRectOnScreen() {
    final box = _zoomPillKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    final topLeft = box.localToGlobal(Offset.zero);
    final bottomRight = box.localToGlobal(box.size.bottomRight(Offset.zero));
    final rect = Rect.fromPoints(topLeft, bottomRight);
    final screen = Offset.zero & MediaQuery.sizeOf(context);
    if (rect.left < 0 ||
        rect.right > screen.width ||
        rect.top < 0 ||
        rect.bottom > screen.height) {
      return null;
    }
    return rect.inflate(4);
  }

  /// The card's rect when it is laid out and fully on screen.
  Rect? _memberRectOnScreen() {
    final box = _memberKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    // Transform both corners so InteractiveViewer's scale is respected
    // (box.size is in unscaled local canvas coordinates).
    final topLeft = box.localToGlobal(Offset.zero);
    final bottomRight = box.localToGlobal(box.size.bottomRight(Offset.zero));
    final rect = Rect.fromPoints(topLeft, bottomRight);
    final screen = Offset.zero & MediaQuery.sizeOf(context);
    if (rect.left < 0 ||
        rect.right > screen.width ||
        rect.top < 0 ||
        rect.bottom > screen.height) {
      return null;
    }
    return Rect.fromLTRB(
      rect.left - 2,
      rect.top - 6,
      rect.right + 2,
      rect.bottom - 4,
    );
  }

  /// Whether the guide bubble fits under [rect] without scrolling itself.
  bool _hasBubbleRoom(Rect rect) =>
      rect.bottom + _bubbleRoom <= MediaQuery.sizeOf(context).height;

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final guide = context.watch<GuideController?>();
    final locked = guide?.inputLocked ?? false;
    final suppressIdleHint =
        locked || _guideOpen || (guide?.isGuideOpen ?? false);
    final isDesktop = Responsive.isDesktop(context);
    final hPad = isDesktop ? 32.0 : 18.0;

    final title = lang.isEnglish
        ? 'Family Tree'
        : (lang.isBicol ? 'Puon kan Pamilya' : 'Puno ng Pamilya');
    final subtitle = lang.isEnglish
        ? 'The lineage of the Lumbao Family'
        : (lang.isBicol
              ? 'An lahi kan Pamilyang Lumbao'
              : 'Ang lahi ng Pamilyang Lumbao');

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                hPad,
                isDesktop ? 24 : 16,
                hPad,
                10,
              ),
              child: PageEntranceBeat(
                animation: widget.entrance,
                begin: 0.06,
                end: 0.62,
                offsetY: 24,
                beginScale: 0.96,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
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
                        color: AppColors.warmDark,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 8),
              child: PageEntranceBeat(
                animation: widget.entrance,
                begin: 0.18,
                end: 0.74,
                offsetY: 18,
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: isDesktop ? 680 : double.infinity,
                    ),
                    child: const FamilySearchBar(),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(hPad, 0, hPad, isDesktop ? 8 : 6),
              child: PageEntranceBeat(
                animation: widget.entrance,
                begin: 0.26,
                end: 0.84,
                offsetY: 16,
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: isDesktop ? 680 : double.infinity,
                    ),
                    child: _FamilyFocusFilterBar(
                      activeFocus: _activeFocus,
                      onSelect: _handleFocusSelected,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageEntranceBeat(
                animation: widget.entrance,
                begin: 0.34,
                end: 1.0,
                offsetY: 20,
                beginScale: 0.97,
                child: _InteractiveFamilyTreeView(
                  key: _treeKey,
                  viewportKey: _treeViewportKey,
                  firstMemberKey: _memberKey,
                  zoomPillKey: _zoomPillKey,
                  activeFocus: _activeFocus,
                  onFocusChanged: _handleTreeFocusChanged,
                  activeTab: widget.activeTab,
                  locked: locked,
                  suppressIdleHint: suppressIdleHint,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
