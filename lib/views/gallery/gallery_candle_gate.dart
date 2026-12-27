part of 'gallery_page.dart';

/// Full-screen solemn moment shown before the Remembrances ("Huling Araw")
/// photos.
///
/// Styled in the unified warm-parchment & botanical-sage editorial voice:
/// subtle tone-on-tone silk waves, corner white-lily sprays, top back button +
/// `SA PAG-ALAALA` heart header, lily-framed portrait medallion, italic serif
/// remembrance message, pillar candle flanked by white lilies with a curved
/// `"Pindutin po"` sage pill, outlined photo-count pill, and a bottom heart
/// divider. Tapping anywhere lights the flame and opens the photos.
class CandleGate extends StatefulWidget {
  final int photoCount;

  const CandleGate({super.key, required this.photoCount});

  @override
  State<CandleGate> createState() => _CandleGateState();
}

class _CandleGateState extends State<CandleGate> with TickerProviderStateMixin {
  static const _portraitAsset = AppAssets.nanayPortrait;
  static const _serifFallback = ['Times New Roman', 'serif'];

  static const double _handPhaseOffset = 0.71;

  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 950),
  )..forward();

  late final AnimationController _handBob = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..repeat(reverse: true);

  late final AnimationController _bloom = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  late final Animation<double> _bloomCurve = CurvedAnimation(
    parent: _bloom,
    curve: Curves.easeOutCubic,
  );

  bool _lit = false;
  Timer? _dismissTimer;

  @override
  void dispose() {
    _entrance.dispose();
    _handBob.dispose();
    _bloom.dispose();
    _dismissTimer?.cancel();
    super.dispose();
  }

  void _lightCandle() {
    if (_lit) return;
    HapticFeedback.lightImpact();
    setState(() => _lit = true);
    _handBob.stop();
    _bloom.forward();
    _dismissTimer = Timer(const Duration(milliseconds: 2100), () {
      if (mounted) Navigator.of(context).pop(true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context).pop(),
        const SingleActivator(LogicalKeyboardKey.space): _lightCandle,
        const SingleActivator(LogicalKeyboardKey.enter): _lightCandle,
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: AppColors.cream,
          body: Semantics(
            button: true,
            label: lang.t('remembrance_gate_label'),
            hint: lang.t('remembrance_gate_subtitle'),
            child: Stack(
              fit: StackFit.expand,
              children: [
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _lightCandle,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // 1. Warm parchment ground + layered bottom silk waves.
                        const Positioned.fill(
                          child: IgnorePointer(
                            child: CustomPaint(
                              painter: _GateParchmentBackdropPainter(),
                            ),
                          ),
                        ),

                        // 2. Soft warm golden radiance blooming over the scene once lit.
                        AnimatedBuilder(
                          animation: _bloomCurve,
                          builder: (context, _) => IgnorePointer(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: RadialGradient(
                                  center: const Alignment(0, 0.14),
                                  radius: 0.95,
                                  colors: [
                                    AppColors.glowGold.withValues(
                                      alpha: 0.42 * _bloomCurve.value,
                                    ),
                                    AppColors.goldLight.withValues(
                                      alpha: 0.18 * _bloomCurve.value,
                                    ),
                                    Colors.transparent,
                                  ],
                                  stops: const [0.0, 0.5, 1.0],
                                ),
                              ),
                            ),
                          ),
                        ),

                        // 3. Main memorial layout.
                        SafeArea(
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              return SingleChildScrollView(
                                physics: const ClampingScrollPhysics(),
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    minHeight: constraints.maxHeight,
                                  ),
                                  child: Center(
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        maxWidth: 460,
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                          20,
                                          56,
                                          20,
                                          22,
                                        ),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            // ── Top header: SA PAG-ALAALA ─
                                            StaggerEntrance(
                                              controller: _entrance,
                                              begin: 0.0,
                                              end: 0.35,
                                              offset: const Offset(0, -6),
                                              child: _topHeader(lang),
                                            ),

                                            const SizedBox(height: 12),

                                            // ── Portrait medallion flanked by lilies ─
                                            const _PortraitMedallion(
                                              asset: _portraitAsset,
                                            ),

                                            const SizedBox(height: 14),

                                            // ── Italic serif headline & subtitle ─────
                                            StaggerEntrance(
                                              controller: _entrance,
                                              begin: 0.25,
                                              end: 0.60,
                                              offset: const Offset(0, 10),
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 6,
                                                    ),
                                                child: Text(
                                                  lang.t(
                                                    'remembrance_gate_title',
                                                  ),
                                                  textAlign: TextAlign.center,
                                                  style: const TextStyle(
                                                    fontFamily:
                                                        'PlayfairDisplay',
                                                    fontFamilyFallback:
                                                        _serifFallback,
                                                    fontStyle: FontStyle.italic,
                                                    fontSize: 26,
                                                    fontWeight: FontWeight.w700,
                                                    height: 1.22,
                                                    letterSpacing: -0.2,
                                                    color: AppColors.warmDark,
                                                  ),
                                                ),
                                              ),
                                            ),

                                            const SizedBox(height: 8),

                                            StaggerEntrance(
                                              controller: _entrance,
                                              begin: 0.38,
                                              end: 0.72,
                                              offset: const Offset(0, 8),
                                              child: AnimatedSwitcher(
                                                duration: const Duration(
                                                  milliseconds: 420,
                                                ),
                                                child: Text(
                                                  _lit
                                                      ? lang.t(
                                                          'remembrance_gate_lit',
                                                        )
                                                      : lang.t(
                                                          'remembrance_gate_subtitle',
                                                        ),
                                                  key: ValueKey(_lit),
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                    fontFamily:
                                                        'PlayfairDisplay',
                                                    fontFamilyFallback:
                                                        _serifFallback,
                                                    fontStyle: FontStyle.italic,
                                                    fontSize: 14.5,
                                                    height: 1.38,
                                                    color: _lit
                                                        ? AppColors.sage
                                                        : AppColors.textDark,
                                                  ),
                                                ),
                                              ),
                                            ),

                                            const SizedBox(height: 12),

                                            // ── Candle + lilies + "Pindutin po" pill ─
                                            StaggerEntrance(
                                              controller: _entrance,
                                              begin: 0.20,
                                              end: 0.70,
                                              offset: const Offset(0, 26),
                                              curve: Curves.easeOutCubic,
                                              child: _candleStage(lang),
                                            ),

                                            const SizedBox(height: 18),

                                            // ── Photo-count pill + hint + heart rule ─
                                            StaggerEntrance(
                                              controller: _entrance,
                                              begin: 0.55,
                                              end: 0.90,
                                              offset: const Offset(0, 10),
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  _photoCountPill(lang),
                                                  const SizedBox(height: 14),
                                                  AnimatedSwitcher(
                                                    duration: const Duration(
                                                      milliseconds: 350,
                                                    ),
                                                    child: Text(
                                                      _lit
                                                          ? lang.t(
                                                              'remembrance_gate_waiting',
                                                            )
                                                          : lang.t(
                                                              'remembrance_gate_tap_hint',
                                                            ),
                                                      key: ValueKey(_lit),
                                                      textAlign:
                                                          TextAlign.center,
                                                      style: const TextStyle(
                                                        fontFamily:
                                                            'PlayfairDisplay',
                                                        fontFamilyFallback:
                                                            _serifFallback,
                                                        fontStyle:
                                                            FontStyle.italic,
                                                        fontSize: 14.5,
                                                        height: 1.35,
                                                        color:
                                                            AppColors.textDark,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 16),
                                                  _bottomHeartDivider(),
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
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // 4. Pinned top-left back button above the tap-to-light layer.
                SafeArea(
                  bottom: false,
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 10, left: 16),
                      child: _backButton(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _backButton() {
    return Tooltip(
      message: 'Back (Esc)',
      child: Material(
        color: AppColors.parchment.withValues(alpha: 0.94),
        shape: CircleBorder(
          side: BorderSide(
            color: AppColors.warmBorder.withValues(alpha: 0.7),
            width: 1.0,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          customBorder: const CircleBorder(),
          mouseCursor: SystemMouseCursors.click,
          onTap: () => Navigator.of(context).pop(),
          child: const SizedBox(
            width: 42,
            height: 42,
            child: Center(
              child: Icon(
                Icons.arrow_back_rounded,
                size: 21,
                color: AppColors.warmDark,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _topHeader(LanguageProvider lang) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: Container(
            height: 0.9,
            color: AppColors.warmBorder.withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(width: 10),
        const Icon(
          Icons.favorite_rounded,
          size: 11,
          color: AppColors.sage,
        ),
        const SizedBox(width: 8),
        Flexible(
          flex: 0,
          child: Text(
            lang.t('remembrance_gate_label').toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'PlayfairDisplay',
              fontFamilyFallback: _serifFallback,
              fontSize: 12,
              letterSpacing: 2.6,
              fontWeight: FontWeight.w600,
              color: AppColors.sage,
            ),
          ),
        ),
        const SizedBox(width: 8),
        const Icon(
          Icons.favorite_rounded,
          size: 11,
          color: AppColors.sage,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            height: 0.9,
            color: AppColors.warmBorder.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }

  Widget _candleStage(LanguageProvider lang) {
    return SizedBox(
      width: 320,
      height: 224,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // Soft warm champagne glow behind the candle.
          AnimatedBuilder(
            animation: _bloomCurve,
            builder: (context, _) {
              final intensity = _lit ? (0.78 + 0.22 * _bloomCurve.value) : 0.45;
              return Container(
                width: 210,
                height: 210,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.glowGold.withValues(alpha: 0.65 * intensity),
                      AppColors.goldLight.withValues(alpha: 0.28 * intensity),
                      AppColors.cream.withValues(alpha: 0.0),
                    ],
                    stops: const [0.0, 0.56, 1.0],
                  ),
                ),
              );
            },
          ),

          // Pillar candle on golden saucer.
          CandleWidget(
            isLit: _lit,
            size: const Size(192, 224),
          ),

          // Symmetrical white lilies & olive leaves hugging the candle base.
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 118,
            child: IgnorePointer(
              child: CustomPaint(
                painter: _SymmetricalLiliesClusterPainter(
                  lilyRadius: 27,
                  spreadFactor: 0.34,
                ),
              ),
            ),
          ),

          // Gently bobbing sage "Pindutin po" pill + curved arrow pointing to
          // the candle wick. Fades out smoothly once lit.
          Positioned(
            right: 4,
            top: 26,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              child: _lit
                  ? const SizedBox.shrink(key: ValueKey('lit'))
                  : AnimatedBuilder(
                      key: const ValueKey('unlit'),
                      animation: _handBob,
                      builder: (context, child) {
                        final bob = math.sin(
                          (_handBob.value + _handPhaseOffset) * 2 * math.pi,
                        );
                        return Transform.translate(
                          offset: Offset(0, bob * 3.5),
                          child: child,
                        );
                      },
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.sage,
                              borderRadius: BorderRadius.circular(999),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.warmDark.withValues(
                                    alpha: 0.14,
                                  ),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Text(
                              lang.t('remembrance_gate_please_tap'),
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.linen,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Padding(
                            padding: EdgeInsets.only(left: 2),
                            child: CustomPaint(
                              size: Size(48, 36),
                              painter: _CurvedTapArrowPainter(),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _photoCountPill(LanguageProvider lang) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
      decoration: BoxDecoration(
        color: AppColors.parchment.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: AppColors.warmBorder.withValues(alpha: 0.75),
          width: 1.0,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.groups_rounded,
            size: 21,
            color: AppColors.sage,
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              '${widget.photoCount} ${lang.t('gallery_photos')}'
              '${lang.t('remembrance_gate_held')}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: AppColors.warmDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bottomHeartDivider() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 88,
          height: 1.0,
          color: AppColors.warmDark.withValues(alpha: 0.45),
        ),
        const SizedBox(width: 12),
        const Icon(
          Icons.favorite_rounded,
          size: 13,
          color: AppColors.sage,
        ),
        const SizedBox(width: 12),
        Container(
          width: 88,
          height: 1.0,
          color: AppColors.warmDark.withValues(alpha: 0.45),
        ),
      ],
    );
  }
}

/// Double-rimmed circular portrait medallion of Nanay flanked symmetrically on
/// the lower-left and lower-right by painted white lilies & olive sprigs.
class _PortraitMedallion extends StatelessWidget {
  final String asset;

  const _PortraitMedallion({required this.asset});

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        width: 244,
        height: 146,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Container(
              width: 138,
              height: 138,
              padding: const EdgeInsets.all(4.5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.parchment.withValues(alpha: 0.7),
                border: Border.all(
                  color: AppColors.warmBorder.withValues(alpha: 0.78),
                  width: 1.1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.warmDark.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Container(
                padding: const EdgeInsets.all(2.5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.parchment,
                  border: Border.all(
                    color: AppColors.gold.withValues(alpha: 0.85),
                    width: 1.4,
                  ),
                ),
                child: ClipOval(
                  child: Image.asset(
                    asset,
                    fit: BoxFit.cover,
                    filterQuality: FilterQuality.high,
                    cacheHeight: ImageDecode.height(256, context),
                    errorBuilder: (c, e, s) => Container(
                      color: AppColors.cream,
                      child: const Icon(
                        Icons.person_outline_rounded,
                        size: 32,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Symmetrical small white lilies + rising olive sprigs hugging the
            // lower left & right sides of the portrait medallion.
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 92,
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _SymmetricalLiliesClusterPainter(
                    lilyRadius: 20,
                    spreadFactor: 0.29,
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

/// Warm parchment backdrop with layered tone-on-tone silk waves along the
/// sides and bottom edge.
class _GateParchmentBackdropPainter extends CustomPainter {
  const _GateParchmentBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.cream);

    // Subtle upper-right diagonal silk wash.
    final rightSwell = Path()
      ..moveTo(w * 0.52, h)
      ..cubicTo(w * 0.76, h * 0.88, w * 0.92, h * 0.66, w, h * 0.42)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(
      rightSwell,
      Paint()..color = AppColors.sandBorder.withValues(alpha: 0.46),
    );

    // Subtle left corner silk swell.
    final leftSwell = Path()
      ..moveTo(0, h * 0.62)
      ..cubicTo(w * 0.16, h * 0.72, w * 0.28, h * 0.86, w * 0.40, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      leftSwell,
      Paint()..color = AppColors.sandBorder.withValues(alpha: 0.36),
    );

    // Gentle layered champagne waves sweeping across the bottom.
    final backWave = Path()
      ..moveTo(0, h * 0.90)
      ..cubicTo(w * 0.28, h * 0.97, w * 0.68, h * 0.88, w, h * 0.82)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      backWave,
      Paint()..color = AppColors.archChampagne.withValues(alpha: 0.24),
    );

    final frontWave = Path()
      ..moveTo(0, h * 0.93)
      ..cubicTo(w * 0.34, h * 0.99, w * 0.72, h * 0.94, w, h * 0.88)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      frontWave,
      Paint()..color = AppColors.archChampagne.withValues(alpha: 0.36),
    );
  }

  @override
  bool shouldRepaint(covariant _GateParchmentBackdropPainter oldDelegate) =>
      false;
}

/// Symmetrical left/right white lily & olive-sprig clusters used around both
/// the portrait medallion and the candle base.
class _SymmetricalLiliesClusterPainter extends CustomPainter {
  final double lilyRadius;
  final double spreadFactor;

  const _SymmetricalLiliesClusterPainter({
    required this.lilyRadius,
    required this.spreadFactor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    _paintHalf(canvas, size, mirrored: false);
    _paintHalf(canvas, size, mirrored: true);
  }

  void _paintHalf(Canvas canvas, Size size, {required bool mirrored}) {
    canvas.save();
    if (mirrored) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }

    final cx = size.width * spreadFactor;
    final cy = size.height - lilyRadius * 1.05;
    final r = lilyRadius;

    // Delicate rising stem & small olive leaves behind the lily.
    final stemPaint = Paint()
      ..color = AppColors.iconBgOlive
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    final twig = Path()
      ..moveTo(cx - r * 0.2, cy)
      ..quadraticBezierTo(cx - r * 0.55, cy - r * 1.1, cx - r * 0.25, cy - r * 2.1);
    canvas.drawPath(twig, stemPaint);

    _drawBotanicalLeaf(canvas, Offset(cx - r * 0.35, cy - r * 1.75), r * 0.62, -1.7);
    _drawBotanicalLeaf(canvas, Offset(cx - r * 0.45, cy - r * 1.3), r * 0.68, -2.35);
    _drawBotanicalLeaf(canvas, Offset(cx - r * 0.28, cy - r * 1.15), r * 0.64, -1.0);
    _drawBotanicalLeaf(canvas, Offset(cx - r * 0.42, cy - r * 0.65), r * 0.95, -2.45);
    _drawBotanicalLeaf(canvas, Offset(cx - r * 0.55, cy - r * 0.10), r * 1.25, -2.85);
    _drawBotanicalLeaf(canvas, Offset(cx - r * 0.45, cy + r * 0.28), r * 1.05, 2.65);

    _drawBotanicalWhiteLily(
      canvas,
      center: Offset(cx, cy),
      radius: r,
      rotation: -0.14,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SymmetricalLiliesClusterPainter oldDelegate) =>
      oldDelegate.lilyRadius != lilyRadius ||
      oldDelegate.spreadFactor != spreadFactor;
}

/// Curved sage-green arrow pointing from the `"Pindutin po"` pill toward the
/// candle wick, with tiny sparkle lines at the tip.
class _CurvedTapArrowPainter extends CustomPainter {
  const _CurvedTapArrowPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.sage
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Curved shaft from top-right down-left.
    final shaft = Path()
      ..moveTo(size.width * 0.82, 2)
      ..cubicTo(
        size.width * 0.78,
        size.height * 0.56,
        size.width * 0.48,
        size.height * 0.68,
        size.width * 0.24,
        size.height * 0.66,
      );
    canvas.drawPath(shaft, paint);

    // Arrowhead pointing left.
    final head = Path()
      ..moveTo(size.width * 0.36, size.height * 0.48)
      ..lineTo(size.width * 0.21, size.height * 0.66)
      ..lineTo(size.width * 0.35, size.height * 0.84);
    canvas.drawPath(head, paint);

    // Three delicate sparkle ticks beside the arrowhead.
    final sparkPaint = Paint()
      ..color = AppColors.warmBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.width * 0.12, size.height * 0.52),
      Offset(size.width * 0.04, size.height * 0.46),
      sparkPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.09, size.height * 0.68),
      Offset(size.width * 0.01, size.height * 0.69),
      sparkPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.13, size.height * 0.82),
      Offset(size.width * 0.06, size.height * 0.90),
      sparkPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CurvedTapArrowPainter oldDelegate) => false;
}

void _drawBotanicalLeaf(
  Canvas canvas,
  Offset origin,
  double length,
  double angle, {
  bool ghost = false,
}) {
  final w = length * 0.30;
  canvas.save();
  canvas.translate(origin.dx, origin.dy);
  canvas.rotate(angle);

  final upper = Path()
    ..moveTo(0, 0)
    ..cubicTo(length * 0.28, -w, length * 0.72, -w * 0.72, length, 0)
    ..close();
  final lower = Path()
    ..moveTo(0, 0)
    ..cubicTo(length * 0.28, w, length * 0.72, w * 0.72, length, 0)
    ..close();

  if (ghost) {
    final fill = Paint()..color = AppColors.archChampagne.withValues(alpha: 0.35);
    canvas.drawPath(upper, fill);
    canvas.drawPath(lower, fill);
  } else {
    canvas.drawPath(
      upper,
      Paint()
        ..shader = const LinearGradient(
          colors: [AppColors.iconBgOlive, AppColors.leafSage],
        ).createShader(Rect.fromLTWH(0, -w, length, w)),
    );
    canvas.drawPath(
      lower,
      Paint()
        ..shader = const LinearGradient(
          colors: [AppColors.sage, AppColors.leafDeep],
        ).createShader(Rect.fromLTWH(0, 0, length, w)),
    );
    canvas.drawLine(
      const Offset(2, 0),
      Offset(length * 0.85, 0),
      Paint()
        ..color = AppColors.leafPale.withValues(alpha: 0.6)
        ..strokeWidth = 0.7
        ..strokeCap = StrokeCap.round,
    );
  }

  canvas.restore();
}

void _drawBotanicalWhiteLily(
  Canvas canvas, {
  required Offset center,
  required double radius,
  required double rotation,
}) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.rotate(rotation);

  canvas.drawCircle(
    const Offset(1, 3),
    radius * 0.72,
    Paint()
      ..color = AppColors.warmMid.withValues(alpha: 0.11)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
  );

  for (var i = 0; i < 3; i++) {
    _drawBotanicalLilyPetal(
      canvas,
      angle: (math.pi / 3) + i * (math.pi * 2 / 3),
      length: radius * 0.94,
      width: radius * 0.42,
      isFront: false,
    );
  }
  for (var i = 0; i < 3; i++) {
    _drawBotanicalLilyPetal(
      canvas,
      angle: i * (math.pi * 2 / 3),
      length: radius,
      width: radius * 0.45,
      isFront: true,
    );
  }

  canvas.drawCircle(
    Offset.zero,
    radius * 0.24,
    Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.flowerHeart.withValues(alpha: 0.75),
          AppColors.paleGold.withValues(alpha: 0.35),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(center: Offset.zero, radius: radius * 0.24),
      ),
  );

  final stamenPaint = Paint()
    ..color = AppColors.goldInk
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.0
    ..strokeCap = StrokeCap.round;
  final antherPaint = Paint()..color = AppColors.amber;

  for (var i = 0; i < 5; i++) {
    final a = -1.6 + i * 0.56;
    final tip = Offset(
      math.cos(a) * radius * 0.42,
      math.sin(a) * radius * 0.42,
    );
    final ctrl = Offset(
      math.cos(a - 0.16) * radius * 0.22,
      math.sin(a - 0.16) * radius * 0.22,
    );
    final p = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(ctrl.dx, ctrl.dy, tip.dx, tip.dy);
    canvas.drawPath(p, stamenPaint);

    canvas.save();
    canvas.translate(tip.dx, tip.dy);
    canvas.rotate(a + 0.45);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 3.6, height: 1.9),
      antherPaint,
    );
    canvas.restore();
  }

  canvas.restore();
}

void _drawBotanicalLilyPetal(
  Canvas canvas, {
  required double angle,
  required double length,
  required double width,
  required bool isFront,
}) {
  canvas.save();
  canvas.rotate(angle);

  final path = Path()
    ..moveTo(0, 0)
    ..cubicTo(
      -width * 0.82,
      -length * 0.28,
      -width * 0.64,
      -length * 0.74,
      0,
      -length,
    )
    ..cubicTo(
      width * 0.64,
      -length * 0.74,
      width * 0.82,
      -length * 0.28,
      0,
      0,
    )
    ..close();

  canvas.drawPath(
    path,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: isFront
            ? const [
                AppColors.medallionGoldLight,
                AppColors.parchment,
                AppColors.petalWhite,
              ]
            : const [
                AppColors.paleGold,
                AppColors.waxDrip,
                AppColors.paper,
              ],
        stops: const [0.0, 0.34, 1.0],
      ).createShader(Rect.fromLTWH(-width, -length, width * 2, length)),
  );

  canvas.drawPath(
    path,
    Paint()
      ..color = AppColors.waxDeep.withValues(alpha: 0.62)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.75,
  );

  canvas.drawLine(
    Offset(0, -length * 0.14),
    Offset(0, -length * 0.78),
    Paint()
      ..color = AppColors.paleGold.withValues(alpha: 0.68)
      ..strokeWidth = 0.8
      ..strokeCap = StrokeCap.round,
  );

  canvas.restore();
}
