part of 'family_page.dart';

/// Fixed canvas geometry for the interactive editorial family tree on the
/// Pamilya tab. The 3 children (Gernan, Rodel Sr., Lorie) sit symmetrically
/// under Nanay Anita, with each child's own apos branching cleanly underneath.
/// Nanay Anita's siblings sit as peers to the right of the root card so the
/// default viewport frames the exact symmetrical lineage while keeping every
/// family member accessible via pan or the bottom legend.
class _EditorialTreeMetrics {
  static const double rootWidth = 368;
  static const double rootHeight = 126;

  static const double childAvatar = 122;
  static const double childWidth = 166;
  static const double childHeight = 178;

  static const double apoAvatar = 82;
  static const double apoWidth = 88;
  static const double apoHeight = 144;
  static const double apoGap = 10;

  static const double siblingAvatar = 92;
  static const double siblingWidth = 136;
  static const double siblingHeight = 148;
  static const double siblingGap = 20;

  static const double branchWidth = apoWidth * 2 + apoGap; // 186
  static const double branchGap = 12;
  static const double row1ToRow2Gap = 96;
  static const double row2ToRow3Gap = 92;
  static const double apoRowGap = 54;
  static const double padX = 10;
  static const double padTop = 10;
  static const double padBottom = 24;
}

enum _TreeNodeKind { root, child, apo, sibling }

class _EditorialTreeNode {
  final FamilyMember member;
  final Rect rect;
  final _TreeNodeKind kind;
  final bool isFirstMember;

  const _EditorialTreeNode({
    required this.member,
    required this.rect,
    required this.kind,
    this.isFirstMember = false,
  });
}

/// A parent point branching into one or more rows of child anchor points.
class _OrganicBranch {
  final Offset parentBottom;
  final List<List<Offset>> childRows;

  const _OrganicBranch({required this.parentBottom, required this.childRows});
}

class _PeerEdge {
  final Offset from;
  final Offset to;

  const _PeerEdge(this.from, this.to);
}

enum _TreeFocus { lola, anak, apo, kapatid }

class _InteractiveFamilyTreeView extends StatefulWidget {
  final GlobalKey viewportKey;
  final GlobalKey firstMemberKey;
  final GlobalKey zoomPillKey;
  final _TreeFocus activeFocus;
  final ValueChanged<_TreeFocus>? onFocusChanged;
  final ValueNotifier<int>? activeTab;
  final bool locked;
  final bool suppressIdleHint;

  const _InteractiveFamilyTreeView({
    super.key,
    required this.viewportKey,
    required this.firstMemberKey,
    required this.zoomPillKey,
    this.activeFocus = _TreeFocus.lola,
    this.onFocusChanged,
    this.activeTab,
    required this.locked,
    this.suppressIdleHint = false,
  });

  @override
  State<_InteractiveFamilyTreeView> createState() =>
      _InteractiveFamilyTreeViewState();
}

class _InteractiveFamilyTreeViewState extends State<_InteractiveFamilyTreeView>
    with SingleTickerProviderStateMixin {
  final TransformationController _transform = TransformationController();
  late final AnimationController _animController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 340),
  );
  Animation<Matrix4>? _matrixAnim;

  late List<_EditorialTreeNode> _nodes;
  late List<_OrganicBranch> _branches;
  late List<_PeerEdge> _siblingEdges;
  late Size _canvasSize;

  // Key framing rects (in canvas coordinates) for one-tap focus jumps.
  late Rect _lineageBounds;
  late Rect _anakBounds;
  late Rect _apoBounds;
  late Rect _kapatidBounds;

  Size _viewportSize = Size.zero;
  bool _didInitialFrame = false;
  late _TreeFocus _activeFocus = widget.activeFocus;

  static const int _familyTab = 2;
  static const Duration _idleDelay = Duration(seconds: 10);
  Timer? _idleTimer;
  bool _showIdleHandHint = false;

  bool get _isTabVisible =>
      widget.activeTab == null || widget.activeTab!.value == _familyTab;

  @override
  void initState() {
    super.initState();
    _buildTreeLayout();
    _animController.addListener(() {
      final anim = _matrixAnim;
      if (anim != null) {
        _transform.value = anim.value;
      }
    });
    widget.activeTab?.addListener(_onTabVisibilityChanged);
    _syncIdleTimer();
  }

  @override
  void didUpdateWidget(covariant _InteractiveFamilyTreeView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.activeTab, widget.activeTab)) {
      oldWidget.activeTab?.removeListener(_onTabVisibilityChanged);
      widget.activeTab?.addListener(_onTabVisibilityChanged);
      _syncIdleTimer();
    } else if (oldWidget.suppressIdleHint != widget.suppressIdleHint) {
      _syncIdleTimer();
    }
  }

  void _onTabVisibilityChanged() => _syncIdleTimer();

  void _syncIdleTimer() {
    if (!_isTabVisible || widget.suppressIdleHint) {
      _idleTimer?.cancel();
      if (_showIdleHandHint && mounted) {
        setState(() => _showIdleHandHint = false);
      }
      return;
    }
    if (!_showIdleHandHint && (_idleTimer == null || !_idleTimer!.isActive)) {
      _scheduleIdleHint();
    }
  }

  void _scheduleIdleHint() {
    _idleTimer?.cancel();
    if (!_isTabVisible || widget.suppressIdleHint) return;
    _idleTimer = Timer(_idleDelay, () {
      if (!mounted || !_isTabVisible || widget.suppressIdleHint) return;
      setState(() => _showIdleHandHint = true);
    });
  }

  void _onCanvasInteractionStart() {
    _idleTimer?.cancel();
    if (_showIdleHandHint) {
      setState(() => _showIdleHandHint = false);
    }
  }

  void _onCanvasMoved() {
    _onCanvasInteractionStart();
    _scheduleIdleHint();
  }

  @override
  void reassemble() {
    super.reassemble();
    _buildTreeLayout();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _fitRect(_lineageBounds, animate: false, maxScale: 1.2);
    });
  }

  @override
  void dispose() {
    _idleTimer?.cancel();
    widget.activeTab?.removeListener(_onTabVisibilityChanged);
    _animController.dispose();
    _transform.dispose();
    super.dispose();
  }

  void _buildTreeLayout() {
    const data = FamilyController.data;
    final childrenGroup = data.groups.firstWhere(
      (g) => g.labelKey == 'family_group_children',
      orElse: () =>
          const FamilyGroup(labelKey: '', subtitleKey: '', members: []),
    );
    final siblingsGroup = data.groups.firstWhere(
      (g) => g.labelKey == 'family_group_siblings',
      orElse: () =>
          const FamilyGroup(labelKey: '', subtitleKey: '', members: []),
    );
    final apoGroup = data.groups.firstWhere(
      (g) => g.labelKey == 'family_group_grandchildren',
      orElse: () =>
          const FamilyGroup(labelKey: '', subtitleKey: '', members: []),
    );

    final children = childrenGroup.members;
    final siblings = siblingsGroup.members;

    final apoByParent = <String, List<FamilyMember>>{};
    for (final apo in apoGroup.members) {
      if (apo.parentName != null &&
          children.any((c) => c.name == apo.parentName)) {
        apoByParent.putIfAbsent(apo.parentName!, () => []).add(apo);
      }
    }

    final nodes = <_EditorialTreeNode>[];
    final branches = <_OrganicBranch>[];
    final peerEdges = <_PeerEdge>[];

    // Symmetrical 3-branch main lineage width.
    final lineageWidth = children.isEmpty
        ? _EditorialTreeMetrics.rootWidth
        : children.length * _EditorialTreeMetrics.branchWidth +
              (children.length - 1) * _EditorialTreeMetrics.branchGap;

    const lineageLeft = _EditorialTreeMetrics.padX;
    final lineageCenterX = lineageLeft + lineageWidth / 2;

    // Row 1: Root card centered directly above the 3 child branches.
    const row1Y = _EditorialTreeMetrics.padTop;
    final rootRect = Rect.fromLTWH(
      lineageCenterX - _EditorialTreeMetrics.rootWidth / 2,
      row1Y,
      _EditorialTreeMetrics.rootWidth,
      _EditorialTreeMetrics.rootHeight,
    );
    nodes.add(
      _EditorialTreeNode(
        member: data.rootMember,
        rect: rootRect,
        kind: _TreeNodeKind.root,
      ),
    );

    // Row 2: 3 Children evenly centered above their own branch columns.
    final row2Y = rootRect.bottom + _EditorialTreeMetrics.row1ToRow2Gap;
    final row3BaseY =
        row2Y +
        _EditorialTreeMetrics.childHeight +
        _EditorialTreeMetrics.row2ToRow3Gap;

    final rootChildAnchors = <Offset>[];
    double maxY = row2Y + _EditorialTreeMetrics.childHeight;
    double anakLeft = double.infinity;
    double anakRight = 0;
    double apoLeft = double.infinity;
    double apoRight = 0;
    double apoTop = row3BaseY;

    for (var i = 0; i < children.length; i++) {
      final child = children[i];
      final branchLeft =
          lineageLeft +
          i *
              (_EditorialTreeMetrics.branchWidth +
                  _EditorialTreeMetrics.branchGap);
      final branchCenterX = branchLeft + _EditorialTreeMetrics.branchWidth / 2;

      final childRect = Rect.fromLTWH(
        branchCenterX - _EditorialTreeMetrics.childWidth / 2,
        row2Y,
        _EditorialTreeMetrics.childWidth,
        _EditorialTreeMetrics.childHeight,
      );
      nodes.add(
        _EditorialTreeNode(
          member: child,
          rect: childRect,
          kind: _TreeNodeKind.child,
          isFirstMember: i == 0,
        ),
      );
      // Anchor at top-center of the circular avatar.
      rootChildAnchors.add(Offset(childRect.center.dx, childRect.top - 4));
      if (childRect.left < anakLeft) anakLeft = childRect.left;
      if (childRect.right > anakRight) anakRight = childRect.right;

      final apos = apoByParent[child.name] ?? const <FamilyMember>[];
      if (apos.isNotEmpty) {
        final childRows = <List<Offset>>[];
        // Chunk into rows of at most 2 apos so every child's branch stays
        // symmetrical and legible on mobile screens.
        for (var start = 0; start < apos.length; start += 2) {
          final end = (start + 2 > apos.length) ? apos.length : start + 2;
          final rowMembers = apos.sublist(start, end);
          final rowIndex = start ~/ 2;
          final rowY =
              row3BaseY +
              rowIndex *
                  (_EditorialTreeMetrics.apoHeight +
                      _EditorialTreeMetrics.apoRowGap);
          final rowWidth =
              rowMembers.length * _EditorialTreeMetrics.apoWidth +
              (rowMembers.length - 1) * _EditorialTreeMetrics.apoGap;
          final rowStartX = branchCenterX - rowWidth / 2;

          final anchors = <Offset>[];
          for (var j = 0; j < rowMembers.length; j++) {
            final apoRect = Rect.fromLTWH(
              rowStartX +
                  j *
                      (_EditorialTreeMetrics.apoWidth +
                          _EditorialTreeMetrics.apoGap),
              rowY,
              _EditorialTreeMetrics.apoWidth,
              _EditorialTreeMetrics.apoHeight,
            );
            nodes.add(
              _EditorialTreeNode(
                member: rowMembers[j],
                rect: apoRect,
                kind: _TreeNodeKind.apo,
              ),
            );
            anchors.add(Offset(apoRect.center.dx, apoRect.top - 4));
            if (apoRect.left < apoLeft) apoLeft = apoRect.left;
            if (apoRect.right > apoRight) apoRight = apoRect.right;
            if (apoRect.bottom > maxY) maxY = apoRect.bottom;
          }
          childRows.add(anchors);
        }

        branches.add(
          _OrganicBranch(
            parentBottom: Offset(childRect.center.dx, childRect.bottom + 2),
            childRows: childRows,
          ),
        );
      }
    }

    if (rootChildAnchors.isNotEmpty) {
      branches.add(
        _OrganicBranch(
          parentBottom: Offset(rootRect.center.dx, rootRect.bottom + 4),
          childRows: [rootChildAnchors],
        ),
      );
    }

    // Siblings sit cleanly to the right of the main lineage on Row 1,
    // connected by a soft dashed peer line.
    double maxX = lineageLeft + lineageWidth;
    double kapatidLeft = rootRect.left;
    double kapatidRight = rootRect.right;
    if (siblings.isNotEmpty) {
      double sx = (maxX > rootRect.right ? maxX : rootRect.right) + 120;
      final sy =
          rootRect.top +
          (_EditorialTreeMetrics.rootHeight -
                  _EditorialTreeMetrics.siblingAvatar) /
              2;
      Offset prevAnchor = Offset(rootRect.right + 6, rootRect.center.dy);
      kapatidLeft = rootRect.left;
      for (final sibling in siblings) {
        final sRect = Rect.fromLTWH(
          sx,
          sy,
          _EditorialTreeMetrics.siblingWidth,
          _EditorialTreeMetrics.siblingHeight,
        );
        nodes.add(
          _EditorialTreeNode(
            member: sibling,
            rect: sRect,
            kind: _TreeNodeKind.sibling,
          ),
        );
        final avatarCenterY = sy + _EditorialTreeMetrics.siblingAvatar / 2;
        final avatarLeft =
            sRect.center.dx - _EditorialTreeMetrics.siblingAvatar / 2;
        final avatarRight =
            sRect.center.dx + _EditorialTreeMetrics.siblingAvatar / 2;
        peerEdges.add(
          _PeerEdge(prevAnchor, Offset(avatarLeft - 6, avatarCenterY)),
        );
        prevAnchor = Offset(avatarRight + 6, avatarCenterY);
        sx +=
            _EditorialTreeMetrics.siblingWidth +
            _EditorialTreeMetrics.siblingGap;
        if (sRect.right > maxX) maxX = sRect.right;
        if (sRect.right > kapatidRight) kapatidRight = sRect.right;
      }
    }

    _nodes = nodes;
    _branches = branches;
    _siblingEdges = peerEdges;
    _canvasSize = Size(
      maxX + _EditorialTreeMetrics.padX,
      maxY + _EditorialTreeMetrics.padBottom,
    );

    _lineageBounds = Rect.fromLTRB(
      lineageLeft,
      row1Y,
      lineageLeft + lineageWidth,
      maxY,
    );
    _anakBounds = anakLeft < anakRight
        ? Rect.fromLTRB(
            anakLeft - 12,
            row1Y,
            anakRight + 12,
            row2Y + _EditorialTreeMetrics.childHeight + 24,
          )
        : _lineageBounds;
    _apoBounds = apoLeft < apoRight
        ? Rect.fromLTRB(apoLeft - 12, apoTop - 24, apoRight + 12, maxY + 12)
        : _lineageBounds;
    _kapatidBounds = Rect.fromLTRB(
      kapatidLeft - 12,
      row1Y - 8,
      kapatidRight + 12,
      row1Y + _EditorialTreeMetrics.siblingHeight + 24,
    );
  }

  void _fitRect(
    Rect targetRect, {
    bool animate = true,
    double maxScale = 1.25,
  }) {
    if (_viewportSize.isEmpty) return;
    final isWide = _viewportSize.width >= Responsive.desktopBreakpoint;
    final padH = isWide ? 36.0 : 6.0;
    final padTop = isWide ? 28.0 : 20.0;
    final padBottom = isWide ? 48.0 : 96.0;
    final availW = (_viewportSize.width - padH * 2).clamp(120.0, 2000.0);
    final availH = (_viewportSize.height - padTop - padBottom).clamp(
      160.0,
      2000.0,
    );

    final scaleX = availW / targetRect.width;
    final scaleY = availH / targetRect.height;
    final scale = (scaleX < scaleY ? scaleX : scaleY).clamp(0.45, maxScale);

    final dx =
        (_viewportSize.width - targetRect.width * scale) / 2 -
        targetRect.left * scale;
    final dy =
        padTop +
        ((availH - targetRect.height * scale) / 2).clamp(0.0, 28.0) -
        targetRect.top * scale;

    final target = Matrix4.identity()
      ..translateByDouble(dx, dy, 0, 1)
      ..scaleByDouble(scale, scale, scale, 1);

    if (!animate || AppMotion.reduceMotion(context)) {
      _animController.stop();
      _transform.value = target;
      return;
    }

    _animController.duration = const Duration(milliseconds: 320);
    _matrixAnim = Matrix4Tween(begin: _transform.value.clone(), end: target)
        .animate(
          CurvedAnimation(parent: _animController, curve: AppMotion.easeOut),
        );
    _animController.forward(from: 0);
  }

  void resetToLineage({bool animate = false}) {
    if (animate) {
      _onCanvasMoved();
    }
    if (_activeFocus != _TreeFocus.lola) {
      setState(() => _activeFocus = _TreeFocus.lola);
    }
    widget.onFocusChanged?.call(_TreeFocus.lola);
    _fitRect(_lineageBounds, animate: animate, maxScale: 1.2);
  }

  void focusOn(_TreeFocus focus) {
    _selectFocus(focus);
  }

  void _selectFocus(_TreeFocus focus) {
    _onCanvasMoved();
    if (_activeFocus != focus) {
      AppMotion.selectionHaptic();
      setState(() => _activeFocus = focus);
    }
    widget.onFocusChanged?.call(focus);
    switch (focus) {
      case _TreeFocus.lola:
        _fitRect(_lineageBounds, maxScale: 1.2);
      case _TreeFocus.anak:
        _fitRect(_anakBounds, maxScale: 1.25);
      case _TreeFocus.apo:
        _fitRect(_apoBounds, maxScale: 1.25);
      case _TreeFocus.kapatid:
        _fitRect(_kapatidBounds, maxScale: 1.15);
    }
  }

  void _zoomBy(double factor, {Offset? focalPoint, bool animate = true}) {
    _onCanvasMoved();
    final matrix = _transform.value.clone();
    final currentScale = matrix.getMaxScaleOnAxis();
    final targetScale = (currentScale * factor).clamp(0.42, 2.2);
    final adjust = targetScale / currentScale;

    final focal =
        focalPoint ??
        Offset(_viewportSize.width / 2, _viewportSize.height * 0.42);
    final scenePoint = _transform.toScene(focal);

    final result = matrix.clone()
      ..translateByDouble(scenePoint.dx, scenePoint.dy, 0, 1)
      ..scaleByDouble(adjust, adjust, adjust, 1)
      ..translateByDouble(-scenePoint.dx, -scenePoint.dy, 0, 1);

    if (!animate || AppMotion.reduceMotion(context)) {
      _animController.stop();
      _transform.value = result;
      return;
    }

    _animController.duration = AppMotion.fast;
    _matrixAnim = Matrix4Tween(begin: _transform.value.clone(), end: result)
        .animate(
          CurvedAnimation(parent: _animController, curve: AppMotion.easeOut),
        );
    _animController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final isDesktop = Responsive.isDesktop(context);
    final hPad = Responsive.horizontalPadding(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final resetTooltip = lang.isEnglish
        ? 'Reset canvas focus'
        : (lang.isBicol
              ? 'Ibalik sa puon an pokus'
              : 'Ibalik sa simula ang pokus');

    return Padding(
      key: widget.viewportKey,
      padding: isDesktop
          ? EdgeInsets.fromLTRB(
              hPad,
              6,
              hPad,
              Responsive.bottomNavClearance(context) * 0.5,
            )
          : EdgeInsets.fromLTRB(hPad, 8, hPad, 12),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.cream,
          borderRadius: AppRadii.cardRadius,
          border: AppBorders.hairline,
        ),
        clipBehavior: Clip.antiAlias,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final nextSize = constraints.biggest;
            if (nextSize != _viewportSize && !nextSize.isEmpty) {
              _viewportSize = nextSize;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted) return;
                if (!_didInitialFrame) {
                  _didInitialFrame = true;
                  _fitRect(_lineageBounds, animate: false, maxScale: 1.2);
                } else {
                  _selectFocus(_activeFocus);
                }
              });
            }

            return Stack(
              fit: StackFit.expand,
              children: [
                // Full-viewport infinite dotted grid synced to the
                // transform matrix: 1 batched drawPoints call, zero
                // widget rebuilds while panning/zooming.
                Positioned.fill(
                  child: IgnorePointer(
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: _FamilyCanvasGridPainter(
                          transform: _transform,
                        ),
                      ),
                    ),
                  ),
                ),
                Listener(
                  onPointerSignal: (event) {
                    if (event is PointerScrollEvent &&
                        HardwareKeyboard.instance.isControlPressed) {
                      final zoomIn = event.scrollDelta.dy < 0;
                      _zoomBy(
                        zoomIn ? 1.12 : 0.89,
                        focalPoint: event.localPosition,
                        animate: false,
                      );
                    }
                  },
                  child: InteractiveViewer(
                    transformationController: _transform,
                    panEnabled: !widget.locked,
                    scaleEnabled: !widget.locked,
                    onInteractionStart: (_) => _onCanvasInteractionStart(),
                    onInteractionEnd: (_) => _scheduleIdleHint(),
                    minScale: 0.42,
                    maxScale: 2.2,
                    constrained: false,
                    boundaryMargin: const EdgeInsets.all(220),
                    child: RepaintBoundary(
                      child: SizedBox(
                        width: _canvasSize.width,
                        height: _canvasSize.height,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            CustomPaint(
                              size: _canvasSize,
                              painter: _OrganicTreePainter(
                                branches: _branches,
                                peerEdges: _siblingEdges,
                              ),
                            ),
                            for (final node in _nodes)
                              Positioned(
                                left: node.rect.left,
                                top: node.rect.top,
                                width: node.rect.width,
                                height: node.rect.height,
                                child: node.kind == _TreeNodeKind.root
                                    ? _EditorialRootNode(member: node.member)
                                    : _EditorialPortraitNode(
                                        key: node.isFirstMember
                                            ? widget.firstMemberKey
                                            : null,
                                        member: node.member,
                                        avatarSize: switch (node.kind) {
                                          _TreeNodeKind.child =>
                                            _EditorialTreeMetrics.childAvatar,
                                          _TreeNodeKind.sibling =>
                                            _EditorialTreeMetrics.siblingAvatar,
                                          _ => _EditorialTreeMetrics.apoAvatar,
                                        },
                                        nameSize: node.kind == _TreeNodeKind.apo
                                            ? 14.0
                                            : 16.5,
                                        nameWeight:
                                            node.kind == _TreeNodeKind.apo
                                            ? FontWeight.w400
                                            : FontWeight.w500,
                                      ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Idle pan hint: appears after 10 seconds of no canvas movement
                // with a soft translucent grey veil over the canvas, and closes
                // as soon as the visitor pans, zooms, or switches focus.
                if (_showIdleHandHint && !widget.suppressIdleHint) ...[
                  Positioned.fill(
                    child: IgnorePointer(
                      child: ColoredBox(
                        color: AppColors.warmDark.withValues(alpha: 0.24),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: _viewportSize.height > 0
                        ? (_viewportSize.height * 0.28).clamp(96.0, 200.0)
                        : 130.0,
                    child: const IgnorePointer(
                      child: ExcludeSemantics(
                        child: Center(child: PanHandHint()),
                      ),
                    ),
                  ),
                ],

                // Top-right floating vertical + / - zoom pill.
                Positioned(
                  right: 16,
                  top: 14,
                  child: _VerticalZoomPill(
                    key: widget.zoomPillKey,
                    onZoomIn: () => _zoomBy(1.22),
                    onZoomOut: () => _zoomBy(0.82),
                  ),
                ),

                // Bottom-right floating reset button inside the canvas to
                // smoothly recenter the default lineage focus if lost.
                Positioned(
                  right: 16,
                  bottom: isDesktop ? 16 : 98 + bottomInset,
                  child: _CanvasResetButton(
                    label: 'Reset',
                    tooltip: resetTooltip,
                    onTap: () => resetToLineage(animate: true),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Horizontal rounded ivory root card for Anita Daiz Lumbao.
class _EditorialRootNode extends StatelessWidget {
  final FamilyMember member;

  const _EditorialRootNode({required this.member});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final subtitle = lang.isEnglish ? 'Beloved Mother' : 'Nanay Anita';

    return HoverBuilder(
      builder: (context, hovered) => PressableScale(
        child: Material(
          color: Colors.transparent,
          borderRadius: AppRadii.cardRadius,
          child: InkWell(
            borderRadius: AppRadii.cardRadius,
            mouseCursor: SystemMouseCursors.click,
            onTap: () => showMemberDetailSheet(context, member),
            child: AnimatedContainer(
              duration: AppMotion.fast,
              curve: AppMotion.easeOut,
              padding: const EdgeInsets.all(14),
              decoration: AppDecorations.card(
                borderColor: hovered
                    ? AppColors.cardOutline
                    : AppBorders.hairlineColor,
                borderWidth: hovered ? 1.2 : AppBorders.hairlineWidth,
                boxShadow: hovered ? AppShadows.cardHover : AppShadows.card,
              ),
              child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: SizedBox(
                    width: 94,
                    height: 94,
                    child: member.photoPath != null
                        ? Image.asset(
                            member.photoPath!,
                            fit: BoxFit.cover,
                            gaplessPlayback: true,
                            filterQuality: FilterQuality.medium,
                            cacheWidth: ImageDecode.width(142, context),
                          )
                        : Container(
                            color: AppColors.blushPaper,
                            alignment: Alignment.center,
                            child: Text(
                              DisplayUtils.initialsOf(member.name),
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontWeight: FontWeight.w700,
                                color: AppColors.roseDeep,
                              ),
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          member.name,
                          maxLines: 1,
                          style: const TextStyle(
                            fontFamily: 'PlayfairDisplay',
                            fontFamilyFallback: ['Times New Roman', 'serif'],
                            fontSize: 23,
                            fontWeight: FontWeight.w600,
                            height: 1.15,
                            letterSpacing: -0.3,
                            color: AppColors.warmDeep,
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.warmMid,
                        ),
                      ),
                      if (member.yearsLabel != null) ...[
                        const SizedBox(height: 3),
                        Text(
                          member.yearsLabel!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14.5,
                            fontWeight: FontWeight.w500,
                            color: AppColors.warmMid,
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
    );
  }
}

/// Circular portrait node with crisp warm-white ring, soft drop shadow,
/// and centered member name underneath.
class _EditorialPortraitNode extends StatelessWidget {
  final FamilyMember member;
  final double avatarSize;
  final double nameSize;
  final FontWeight nameWeight;

  const _EditorialPortraitNode({
    super.key,
    required this.member,
    required this.avatarSize,
    required this.nameSize,
    required this.nameWeight,
  });

  @override
  Widget build(BuildContext context) {
    final initials = DisplayUtils.initialsOf(member.name);
    final ringWidth = avatarSize >= 80 ? 4.0 : 3.2;

    return HoverBuilder(
      builder: (context, hovered) => PressableScale(
        pressedScale: 0.95,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => showMemberDetailSheet(context, member),
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: AppMotion.fast,
                  curve: AppMotion.easeOut,
                  width: avatarSize,
                  height: avatarSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.parchment,
                    border: Border.all(
                      color: hovered ? AppColors.sage : AppColors.parchment,
                      width: ringWidth,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.warmDark.withValues(
                          alpha: hovered ? 0.18 : 0.11,
                        ),
                        blurRadius: hovered ? 14 : 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: member.photoPath != null
                        ? Image.asset(
                            member.photoPath!,
                            fit: BoxFit.cover,
                            gaplessPlayback: true,
                            filterQuality: FilterQuality.medium,
                            cacheWidth: ImageDecode.width(
                              avatarSize * 1.5,
                              context,
                            ),
                            errorBuilder: (_, _, _) => _initialsFill(initials),
                          )
                        : _initialsFill(initials),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  member.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: nameSize,
                    fontWeight: nameWeight,
                    height: 1.2,
                    color: hovered ? AppColors.sage : AppColors.warmDark,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _initialsFill(String initials) {
    return Container(
      color: AppColors.blushPaper,
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: avatarSize * 0.28,
          fontWeight: FontWeight.w600,
          color: AppColors.roseDeep,
        ),
      ),
    );
  }
}

/// Paints an infinite full-viewport dotted canvas grid that tracks the
/// [InteractiveViewer] transform in a single batched `drawRawPoints` call
/// using a reused [Float32List] buffer (zero per-frame Offset allocations and
/// zero widget rebuilds while panning/zooming).
class _FamilyCanvasGridPainter extends CustomPainter {
  final TransformationController transform;

  static final Paint _dotPaint = Paint()
    ..color = const Color(0x8CD1D5DB)
    ..strokeCap = StrokeCap.round;

  Float32List _buffer = Float32List(0);

  _FamilyCanvasGridPainter({required this.transform})
    : super(repaint: transform);

  @override
  void paint(Canvas canvas, Size size) {
    final matrix = transform.value;
    final scale = matrix.getMaxScaleOnAxis().clamp(0.42, 2.2);
    final tx = matrix.storage[12];
    final ty = matrix.storage[13];

    // Floor dot spacing at 18px so zoomed-out views stay crisp without
    // flooding low-end GPUs with thousands of dense points.
    final step = math.max(18.0, 28.0 * scale);
    final startX = (tx + 14.0 * scale) % step;
    final startY = (ty + 14.0 * scale) % step;

    final cols = ((size.width - startX) / step).ceil();
    final rows = ((size.height - startY) / step).ceil();
    if (cols <= 0 || rows <= 0) return;

    final needed = cols * rows * 2;
    if (_buffer.length < needed) {
      _buffer = Float32List(needed);
    }

    var i = 0;
    for (var y = startY; y < size.height; y += step) {
      for (var x = startX; x < size.width; x += step) {
        if (i + 1 >= _buffer.length) break;
        _buffer[i++] = x;
        _buffer[i++] = y;
      }
    }

    if (i == 0) return;

    _dotPaint.strokeWidth = (2.6 * scale).clamp(1.6, 4.0);
    canvas.drawRawPoints(
      PointMode.points,
      Float32List.sublistView(_buffer, 0, i),
      _dotPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _FamilyCanvasGridPainter oldDelegate) =>
      oldDelegate.transform != transform;
}

class _OrganicTreePainter extends CustomPainter {
  final List<_OrganicBranch> branches;
  final List<_PeerEdge> peerEdges;

  const _OrganicTreePainter({required this.branches, required this.peerEdges});

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = AppColors.warmBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    for (final branch in branches) {
      final px = branch.parentBottom.dx;
      final py = branch.parentBottom.dy;
      var trunkTopY = py;

      for (var r = 0; r < branch.childRows.length; r++) {
        final row = branch.childRows[r];
        if (row.isEmpty) continue;
        final childY = row.first.dy;
        final busY = r == 0 ? py + (childY - py) * 0.50 : childY - 26.0;

        // Vertical trunk down to this row's horizontal bus.
        canvas.drawLine(Offset(px, trunkTopY), Offset(px, busY), linePaint);

        for (final target in row) {
          final cx = target.dx;
          final cy = target.dy;
          final dx = cx - px;

          if (dx.abs() < 1.0) {
            // Directly centered child: clean vertical stem.
            canvas.drawLine(Offset(px, busY), Offset(cx, cy), linePaint);
          } else {
            final dir = dx > 0 ? 1.0 : -1.0;
            final maxRadius = (dx.abs() / 2).clamp(0.0, 12.0);
            final verticalSpan = (cy - busY).abs();
            final radius =
                (maxRadius < verticalSpan / 2 ? maxRadius : verticalSpan / 2)
                    .clamp(0.0, 12.0);

            final path = Path()
              ..moveTo(px, busY - radius)
              ..quadraticBezierTo(px, busY, px + dir * radius, busY)
              ..lineTo(cx - dir * radius, busY)
              ..quadraticBezierTo(cx, busY, cx, busY + radius)
              ..lineTo(cx, cy);
            canvas.drawPath(path, linePaint);
          }
        }

        // If another row of children follows under the same parent, carry the
        // center trunk down past the current row cleanly between the pair.
        trunkTopY = busY;
      }
    }

    // Subtle dashed horizontal peer lines to siblings.
    if (peerEdges.isNotEmpty) {
      final peerPaint = Paint()
        ..color = AppColors.warmBorder.withValues(alpha: 0.78)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..strokeCap = StrokeCap.round;

      const dash = 5.0;
      const gap = 4.0;
      for (final edge in peerEdges) {
        final delta = edge.to - edge.from;
        final dist = delta.distance;
        if (dist <= 0) continue;
        final unit = delta / dist;
        var d = 0.0;
        while (d < dist) {
          final start = edge.from + unit * d;
          final end = edge.from + unit * (d + dash).clamp(0.0, dist);
          canvas.drawLine(start, end, peerPaint);
          d += dash + gap;
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _OrganicTreePainter oldDelegate) =>
      !identical(oldDelegate.branches, branches) ||
      !identical(oldDelegate.peerEdges, peerEdges);
}

/// Compact horizontal focus filter bar aligned to the exact width of the
/// Family search bar, outside the interactive tree canvas.
class _FamilyFocusFilterBar extends StatelessWidget {
  final _TreeFocus activeFocus;
  final ValueChanged<_TreeFocus> onSelect;

  const _FamilyFocusFilterBar({
    required this.activeFocus,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final isDesktop = Responsive.isDesktop(context);
    final isEn = lang.isEnglish;

    final items = <({int flex, Widget child})>[
      (
        flex: isEn ? 9 : 10,
        child: _LegendItem(
          label: 'Lola',
          active: activeFocus == _TreeFocus.lola,
          onTap: () => onSelect(_TreeFocus.lola),
          leading: Container(
            width: isDesktop ? 22 : 19,
            height: isDesktop ? 22 : 19,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.paper, width: 1.4),
            ),
            child: ClipOval(
              child: Image.asset(
                FamilyController.data.rootMember.photoPath!,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.medium,
                cacheWidth: ImageDecode.width(isDesktop ? 44 : 38, context),
              ),
            ),
          ),
        ),
      ),
      (
        flex: isEn ? 11 : 10,
        child: _LegendItem(
          label: isEn ? 'Children' : 'Anak',
          active: activeFocus == _TreeFocus.anak,
          onTap: () => onSelect(_TreeFocus.anak),
          leading: Icon(
            Icons.person_outline_rounded,
            size: isDesktop ? 17 : 15,
            color: activeFocus == _TreeFocus.anak
                ? AppColors.linen
                : AppColors.warmDark,
          ),
        ),
      ),
      (
        flex: isEn ? 14 : 9,
        child: _LegendItem(
          label: isEn ? 'Grandchildren' : 'Apo',
          active: activeFocus == _TreeFocus.apo,
          onTap: () => onSelect(_TreeFocus.apo),
          leading: Icon(
            Icons.people_outline_rounded,
            size: isDesktop ? 17 : 15,
            color: activeFocus == _TreeFocus.apo
                ? AppColors.linen
                : AppColors.warmDark,
          ),
        ),
      ),
      (
        flex: isEn ? 11 : 12,
        child: _LegendItem(
          label: isEn ? 'Siblings' : 'Kapatid',
          active: activeFocus == _TreeFocus.kapatid,
          onTap: () => onSelect(_TreeFocus.kapatid),
          leading: AppKapatidIcon(
            size: isDesktop ? 17 : 15,
            color: activeFocus == _TreeFocus.kapatid
                ? AppColors.linen
                : AppColors.warmDark,
          ),
        ),
      ),
    ];

    final gap = isDesktop ? 8.0 : 6.0;
    return Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) SizedBox(width: gap),
          Expanded(flex: items[i].flex, child: items[i].child),
        ],
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Widget leading;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _LegendItem({
    required this.leading,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    final pillRadius = AppRadii.pillRadius;
    return HoverBuilder(
      builder: (context, hovered) => PressableScale(
        child: Material(
          color: Colors.transparent,
          borderRadius: pillRadius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            borderRadius: pillRadius,
            mouseCursor: SystemMouseCursors.click,
            onTap: onTap,
            child: AnimatedContainer(
              duration: AppMotion.fast,
              curve: AppMotion.easeOut,
              height: 40,
              padding: EdgeInsets.symmetric(horizontal: isDesktop ? 10 : 6),
              decoration: BoxDecoration(
                color: active
                    ? AppColors.botanicalGreen
                    : (hovered ? AppColors.fieldFill : AppColors.paper),
                borderRadius: pillRadius,
                border: Border.all(
                  color: active
                      ? AppColors.botanicalGreen
                      : AppBorders.hairlineColor,
                  width: AppBorders.hairlineWidth,
                ),
              ),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      leading,
                      SizedBox(width: isDesktop ? 6 : 4),
                      Text(
                        label,
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: isDesktop ? 13 : 12,
                          fontWeight: active
                              ? FontWeight.w500
                              : FontWeight.w400,
                          color: active ? AppColors.linen : AppColors.warmDark,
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
  }
}

class _VerticalZoomPill extends StatelessWidget {
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;

  const _VerticalZoomPill({
    super.key,
    required this.onZoomIn,
    required this.onZoomOut,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      decoration: BoxDecoration(
        color: AppColors.paper.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(14),
        border: AppBorders.hairline,
        boxShadow: AppShadows.floating,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PressableScale(
            pressedScale: 0.92,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                mouseCursor: SystemMouseCursors.click,
                onTap: onZoomIn,
                child: const SizedBox(
                  width: 42,
                  height: 42,
                  child: Icon(
                    Icons.add_rounded,
                    size: 20,
                    color: AppColors.warmDark,
                  ),
                ),
              ),
            ),
          ),
          Container(height: 1, width: 24, color: AppColors.border),
          PressableScale(
            pressedScale: 0.92,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                mouseCursor: SystemMouseCursors.click,
                onTap: onZoomOut,
                child: const SizedBox(
                  width: 42,
                  height: 42,
                  child: Icon(
                    Icons.remove_rounded,
                    size: 20,
                    color: AppColors.warmDark,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Floating reset pill inside the family tree canvas that smoothly recenters
/// the default lineage focus whenever the visitor pans or zooms away.
class _CanvasResetButton extends StatelessWidget {
  final String label;
  final String tooltip;
  final VoidCallback onTap;

  const _CanvasResetButton({
    required this.label,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(14);
    return PressableScale(
      child: Tooltip(
        message: tooltip,
        child: Semantics(
          button: true,
          label: tooltip,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.paper.withValues(alpha: 0.94),
              borderRadius: radius,
              border: AppBorders.hairline,
              boxShadow: AppShadows.floating,
            ),
            clipBehavior: Clip.antiAlias,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: radius,
                mouseCursor: SystemMouseCursors.click,
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.restart_alt_rounded,
                        size: 18,
                        color: AppColors.warmDark,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        label,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.warmDark,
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
  }
}
