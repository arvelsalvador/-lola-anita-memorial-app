part of 'home_page.dart';

/// Botanical memorial hero matching the warm ivory card design:
/// sweeping tone-on-tone parchment waves, top-corner white lilies, curved
/// olive-sage `• SA MAHAL NA ALAALA •` arc header, circular portrait of
/// Nanay Anita framed in a double gold ring with a lower laurel-and-lily
/// wreath, italic PlayfairDisplay name, olive-outlined `1940 • 2025` pill,
/// heart divider, two-line italic memorial quote, and diamond divider.
class LolaHeroHeader extends StatelessWidget {
  const LolaHeroHeader({
    super.key,
    required this.model,
    this.onTap,
    this.showBackdrop = true,
  });

  final HomeModel model;
  final VoidCallback? onTap;
  final bool showBackdrop;

  static const _serifFallback = ['Times New Roman', 'serif'];

  ({String line1, String line2}) _splitQuote(String raw) {
    final parts = raw
        .split('\n')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    if (parts.isEmpty) return (line1: '', line2: '');

    var first = parts.first;
    if (first.endsWith(',')) {
      first = '${first.substring(0, first.length - 1)}.';
    } else if (!first.endsWith('.') &&
        !first.endsWith('!') &&
        !first.endsWith('?')) {
      first = '$first.';
    }
    final quotedFirst = '\u201C$first\u201D';
    final second = parts.length > 1 ? parts.skip(1).join(' ') : '';
    return (line1: quotedFirst, line2: second);
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final arcTitle = lang.t('splash_subtitle').toUpperCase();
    final quote = _splitQuote(lang.t('splash_quote'));

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;

        return ClipRect(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: MouseRegion(
              cursor: onTap != null
                  ? SystemMouseCursors.click
                  : SystemMouseCursors.basic,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Warm ivory parchment ground, sweeping silk ribbons,
                  // and layered bottom waves.
                  if (showBackdrop)
                    CustomPaint(
                      size: Size(w, h),
                      painter: const MemorialParchmentBackdropPainter(),
                    ),

                  Center(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
                      child: MediaQuery.withClampedTextScaling(
                        maxScaleFactor: 1.15,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.center,
                          child: SizedBox(
                            width: 390,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                // ── Curved arc header + circular portrait wreath ──
                                SizedBox(
                                  width: 340,
                                  height: 274,
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    alignment: Alignment.topCenter,
                                    children: [
                                      Positioned(
                                        top: 0,
                                        child: _CurvedHeroArcText(
                                          text: arcTitle,
                                          color: AppColors.sage,
                                        ),
                                      ),
                                      Positioned(
                                        top: 30,
                                        child: Semantics(
                                          label: lang.t('hero_portrait_label', {
                                            'name': model.name,
                                          }),
                                          image: true,
                                          child:
                                              const _CircularPortraitWithWreath(),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(height: 6),

                                // ── Italic serif full name ─────────────────────
                                Semantics(
                                  header: true,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      model.name,
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      style: const TextStyle(
                                        fontFamily: 'PlayfairDisplay',
                                        fontFamilyFallback: _serifFallback,
                                        fontStyle: FontStyle.italic,
                                        fontSize: 38,
                                        fontWeight: FontWeight.w700,
                                        height: 1.1,
                                        letterSpacing: 0.1,
                                        color: AppColors.warmDeep,
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 12),

                                // ── Olive-outlined years pill (1940 • 2025) ───
                                Semantics(
                                  label: lang.t('hero_years_label', {
                                    'birth': '${model.birthYear}',
                                    'passing': '${model.passingYear}',
                                  }),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 28,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.paper.withValues(
                                        alpha: 0.45,
                                      ),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: AppColors.sage,
                                        width: 1.25,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          '${model.birthYear}',
                                          style: const TextStyle(
                                            fontFamily: 'PlayfairDisplay',
                                            fontFamilyFallback: _serifFallback,
                                            fontStyle: FontStyle.italic,
                                            fontSize: 21,
                                            fontWeight: FontWeight.w500,
                                            letterSpacing: 1.4,
                                            height: 1.15,
                                            color: AppColors.warmDeep,
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14,
                                          ),
                                          child: Container(
                                            width: 5.5,
                                            height: 5.5,
                                            decoration: const BoxDecoration(
                                              color: AppColors.sage,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          '${model.passingYear}',
                                          style: const TextStyle(
                                            fontFamily: 'PlayfairDisplay',
                                            fontFamilyFallback: _serifFallback,
                                            fontStyle: FontStyle.italic,
                                            fontSize: 21,
                                            fontWeight: FontWeight.w500,
                                            letterSpacing: 1.4,
                                            height: 1.15,
                                            color: AppColors.warmDeep,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 14),

                                // ── Olive line ♥ olive line divider ───────────
                                const _HeroOrnamentRule(
                                  centerWidget: Icon(
                                    Icons.favorite_rounded,
                                    size: 15,
                                    color: AppColors.sage,
                                  ),
                                  totalWidth: 274,
                                ),

                                const SizedBox(height: 12),

                                // ── Two-line italic memorial quote ────────────
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (quote.line1.isNotEmpty)
                                        Text(
                                          quote.line1,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            fontFamily: 'PlayfairDisplay',
                                            fontFamilyFallback: _serifFallback,
                                            fontStyle: FontStyle.italic,
                                            fontSize: 17.5,
                                            fontWeight: FontWeight.w600,
                                            height: 1.35,
                                            color: AppColors.warmDark,
                                          ),
                                        ),
                                      if (quote.line2.isNotEmpty) ...[
                                        const SizedBox(height: 6),
                                        Text(
                                          quote.line2,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            fontFamily: 'PlayfairDisplay',
                                            fontFamilyFallback: _serifFallback,
                                            fontStyle: FontStyle.italic,
                                            fontSize: 16.5,
                                            fontWeight: FontWeight.w400,
                                            height: 1.35,
                                            color: AppColors.warmDark,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),

                                const SizedBox(height: 16),

                                // ── Olive line ◆ olive line divider ───────────
                                _HeroOrnamentRule(
                                  centerWidget: Transform.rotate(
                                    angle: math.pi / 4,
                                    child: Container(
                                      width: 7.5,
                                      height: 7.5,
                                      color: AppColors.sage,
                                    ),
                                  ),
                                  totalWidth: 214,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Thin horizontal sage rule interrupted by a centered emblem (heart or diamond).
class _HeroOrnamentRule extends StatelessWidget {
  const _HeroOrnamentRule({
    required this.centerWidget,
    required this.totalWidth,
  });

  final Widget centerWidget;
  final double totalWidth;

  @override
  Widget build(BuildContext context) {
    final lineColor = AppColors.sage.withValues(alpha: 0.72);
    return SizedBox(
      width: totalWidth,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(child: Container(height: 1.0, color: lineColor)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: centerWidget,
          ),
          Expanded(child: Container(height: 1.0, color: lineColor)),
        ],
      ),
    );
  }
}

/// Curved uppercase serif header (`• SA MAHAL NA ALAALA •`) hugging the top
/// of the circular portrait medallion.
class _CurvedHeroArcText extends StatefulWidget {
  const _CurvedHeroArcText({
    required this.text,
    required this.color,
  });

  final String text;
  final Color color;

  static const _radius = 164.0;
  static const _dotGap = 11.0;
  static const _dotRadius = 2.6;

  @override
  State<_CurvedHeroArcText> createState() => _CurvedHeroArcTextState();
}

class _CurvedHeroArcTextState extends State<_CurvedHeroArcText> {
  static const _serifFallback = ['Times New Roman', 'serif'];

  TextPainter? _whole;
  List<TextPainter>? _chars;
  double _totalWidth = 0;
  double _glyphHeight = 0;
  String? _cachedText;
  TextScaler? _cachedScaler;
  Color? _cachedColor;

  void _layoutIfNeeded() {
    final textScaler = MediaQuery.textScalerOf(context);
    if (_chars != null &&
        _cachedText == widget.text &&
        _cachedScaler == textScaler &&
        _cachedColor == widget.color) {
      return;
    }
    _whole?.dispose();
    if (_chars != null) {
      for (final tp in _chars!) {
        tp.dispose();
      }
    }

    final style = TextStyle(
      fontFamily: 'PlayfairDisplay',
      fontFamilyFallback: _serifFallback,
      fontSize: 13.5,
      fontWeight: FontWeight.w600,
      letterSpacing: 1.8,
      color: widget.color,
      height: 1.1,
    );

    _whole = TextPainter(
      text: TextSpan(text: widget.text, style: style),
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
    )..layout();

    final chars = <TextPainter>[];
    var totalWidth = 0.0;
    for (final rune in widget.text.runes) {
      final tp = TextPainter(
        text: TextSpan(text: String.fromCharCode(rune), style: style),
        textDirection: TextDirection.ltr,
        textScaler: textScaler,
      )..layout();
      chars.add(tp);
      totalWidth += tp.width;
    }

    _chars = chars;
    _cachedText = widget.text;
    _cachedScaler = textScaler;
    _cachedColor = widget.color;
    _totalWidth = totalWidth;
    _glyphHeight = _whole!.height;
  }

  @override
  void dispose() {
    _whole?.dispose();
    _whole = null;
    if (_chars != null) {
      for (final tp in _chars!) {
        tp.dispose();
      }
      _chars = null;
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _layoutIfNeeded();
    final chars = _chars!;
    final totalWidth = _totalWidth;
    final glyphHeight = _glyphHeight;

    const radius = _CurvedHeroArcText._radius;
    const dotGap = _CurvedHeroArcText._dotGap;
    const dotRadius = _CurvedHeroArcText._dotRadius;

    final dotAngle = totalWidth / radius / 2 + dotGap / radius;
    final drop = radius * (1 - math.cos(dotAngle));
    final width = 2 * (radius * math.sin(dotAngle) + dotRadius + 2);
    final height = drop + glyphHeight + dotRadius + 4;

    return Semantics(
      label: widget.text,
      header: true,
      child: CustomPaint(
        size: Size(width, height),
        painter: _CurvedHeroArcPainter(
          chars: chars,
          totalWidth: totalWidth,
          glyphHeight: glyphHeight,
          radius: radius,
          dotAngle: dotAngle,
          dotRadius: dotRadius,
          color: widget.color,
        ),
      ),
    );
  }
}

class _CurvedHeroArcPainter extends CustomPainter {
  const _CurvedHeroArcPainter({
    required this.chars,
    required this.totalWidth,
    required this.glyphHeight,
    required this.radius,
    required this.dotAngle,
    required this.dotRadius,
    required this.color,
  });

  final List<TextPainter> chars;
  final double totalWidth;
  final double glyphHeight;
  final double radius;
  final double dotAngle;
  final double dotRadius;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = radius + glyphHeight / 2 + 1;

    final dotPaint = Paint()..color = color;
    for (final sign in const [-1.0, 1.0]) {
      canvas.drawCircle(
        Offset(
          cx + radius * math.sin(sign * dotAngle),
          cy - radius * math.cos(dotAngle),
        ),
        dotRadius,
        dotPaint,
      );
    }

    var offset = -totalWidth / 2;
    for (final tp in chars) {
      final w = tp.width;
      final angle = (offset + w / 2) / radius;
      final x = cx + radius * math.sin(angle);
      final y = cy - radius * math.cos(angle);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(angle);
      tp.paint(canvas, Offset(-w / 2, -tp.height / 2));
      canvas.restore();
      offset += w;
    }
  }

  @override
  bool shouldRepaint(covariant _CurvedHeroArcPainter oldDelegate) {
    return oldDelegate.chars.length != chars.length ||
        oldDelegate.totalWidth != totalWidth ||
        oldDelegate.color != color;
  }
}

/// Circular portrait of Nanay Anita inside a double metallic-gold ring with a
/// soft warm glow behind her and a symmetrical lower wreath of olive/gold
/// laurel branches and three white lilies.
class _CircularPortraitWithWreath extends StatelessWidget {
  const _CircularPortraitWithWreath();

  static const double _boxWidth = 286;
  static const double _boxHeight = 242;
  static const double _circleSize = 186;
  static const double _circleTop = 10;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _boxWidth,
      height: _boxHeight,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          // 1. Soft radial ivory-champagne backdrop & portrait clipped to circle.
          Positioned(
            top: _circleTop,
            child: Container(
              width: _circleSize,
              height: _circleSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: const Alignment(0, -0.15),
                  radius: 0.72,
                  colors: [
                    AppColors.paper,
                    AppColors.haloCream,
                    AppColors.goldLight.withValues(alpha: 0.92),
                  ],
                  stops: const [0.0, 0.56, 1.0],
                ),
              ),
              child: ClipOval(
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Image.asset(
                    AppAssets.nanayHeroCutout,
                    fit: BoxFit.contain,
                    alignment: Alignment.bottomCenter,
                    filterQuality: FilterQuality.high,
                    errorBuilder: (_, _, _) => Image.asset(
                      AppAssets.nanayPortrait,
                      fit: BoxFit.cover,
                      alignment: const Alignment(0, -0.20),
                      filterQuality: FilterQuality.high,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // 2. Double metallic gold ring + lower laurel wreath & 3 white lilies.
          const Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _CircularWreathFramePainter(
                  circleRadius: _circleSize / 2,
                  circleCenterY: _circleTop + _circleSize / 2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Paints the double gold circular ring and the symmetrical lower wreath of
/// golden-olive branches, leaves, and three radiant white lilies.
class _CircularWreathFramePainter extends CustomPainter {
  const _CircularWreathFramePainter({
    required this.circleRadius,
    required this.circleCenterY,
  });

  final double circleRadius;
  final double circleCenterY;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, circleCenterY);

    // 1. Double metallic gold rings around the portrait opening.
    final ringBounds = Rect.fromCircle(center: center, radius: circleRadius + 6);
    final goldShader = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        AppColors.medallionGoldLight,
        AppColors.medallionGoldDeep,
        AppColors.gold,
        AppColors.medallionGoldDeep,
      ],
      stops: [0.0, 0.35, 0.68, 1.0],
    ).createShader(ringBounds);

    canvas.drawCircle(
      center,
      circleRadius + 0.5,
      Paint()
        ..shader = goldShader
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    canvas.drawCircle(
      center,
      circleRadius + 5.5,
      Paint()
        ..shader = goldShader
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );

    // 2. Symmetrical left & right laurel branches + side white lilies.
    _paintHalfWreath(canvas, size, center, mirrored: false);
    _paintHalfWreath(canvas, size, center, mirrored: true);

    // 3. Bottom-center smaller white lily with tiny sage leaves behind it.
    final bottomCenter = Offset(center.dx, center.dy + circleRadius + 7);
    _drawWreathLeaf(canvas, bottomCenter + const Offset(-10, 5), 18, 2.55, true);
    _drawWreathLeaf(canvas, bottomCenter + const Offset(10, 5), 18, 0.59, true);
    _drawWreathLeaf(canvas, bottomCenter + const Offset(0, 7), 15, math.pi / 2, true);
    _drawWreathLily(
      canvas,
      center: bottomCenter,
      radius: 21,
      rotation: 0.0,
    );
  }

  void _paintHalfWreath(
    Canvas canvas,
    Size size,
    Offset center, {
    required bool mirrored,
  }) {
    canvas.save();
    if (mirrored) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }

    final r = circleRadius + 10;
    final stemPaint = Paint()
      ..color = AppColors.medallionGoldDeep.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.45
      ..strokeCap = StrokeCap.round;

    // Graceful curved laurel stem hugging the lower-left arc of the frame.
    final arcStem = Path();
    const startAngle = math.pi * 0.52;
    const endAngle = math.pi * 1.11;
    const steps = 20;
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final a = startAngle + (endAngle - startAngle) * t;
      final radialOffset = r + math.sin(t * math.pi) * 6.0;
      final pt = Offset(
        center.dx + math.cos(a) * radialOffset,
        center.dy + math.sin(a) * radialOffset,
      );
      if (i == 0) {
        arcStem.moveTo(pt.dx, pt.dy);
      } else {
        arcStem.lineTo(pt.dx, pt.dy);
      }
    }
    canvas.drawPath(arcStem, stemPaint);

    // Alternating gold & olive leaves along the lower-to-upper-left arc.
    final leafSpecs = <({double t, double len, double tilt, bool isOlive})>[
      (t: 0.14, len: 18, tilt: -0.55, isOlive: true),
      (t: 0.22, len: 20, tilt: 0.60, isOlive: false),
      (t: 0.32, len: 22, tilt: -0.50, isOlive: false),
      (t: 0.40, len: 21, tilt: 0.55, isOlive: true),
      (t: 0.62, len: 23, tilt: -0.45, isOlive: true),
      (t: 0.70, len: 21, tilt: 0.50, isOlive: false),
      (t: 0.78, len: 20, tilt: -0.45, isOlive: false),
      (t: 0.86, len: 18, tilt: 0.42, isOlive: true),
      (t: 0.94, len: 16, tilt: -0.35, isOlive: false),
      (t: 1.00, len: 15, tilt: 0.05, isOlive: false),
    ];

    for (final spec in leafSpecs) {
      final a = startAngle + (endAngle - startAngle) * spec.t;
      final radialOffset = r + math.sin(spec.t * math.pi) * 6.0;
      final base = Offset(
        center.dx + math.cos(a) * radialOffset,
        center.dy + math.sin(a) * radialOffset,
      );
      // Tangent pointing counter-clockwise/upward along the left arc.
      final tangent = a + math.pi / 2;
      _drawWreathLeaf(
        canvas,
        base,
        spec.len,
        tangent + spec.tilt,
        spec.isOlive,
      );
    }

    // Lush olive leaves fanning behind the side lily (~7:45 position).
    const lilyAngle = math.pi * 0.79;
    final lilyCenter = Offset(
      center.dx + math.cos(lilyAngle) * (circleRadius + 8),
      center.dy + math.sin(lilyAngle) * (circleRadius + 8),
    );
    _drawWreathLeaf(canvas, lilyCenter + const Offset(-10, -14), 30, -2.35, true);
    _drawWreathLeaf(canvas, lilyCenter + const Offset(-16, 0), 30, 2.95, true);
    _drawWreathLeaf(canvas, lilyCenter + const Offset(-10, 14), 28, 2.35, true);
    _drawWreathLeaf(canvas, lilyCenter + const Offset(10, -16), 26, -1.05, true);

    // Side 6-petal white lily.
    _drawWreathLily(
      canvas,
      center: lilyCenter,
      radius: 31,
      rotation: -0.22,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CircularWreathFramePainter oldDelegate) =>
      oldDelegate.circleRadius != circleRadius ||
      oldDelegate.circleCenterY != circleCenterY;
}

/// Paints the warm ivory parchment backdrop, soft diagonal silk ribbons,
/// and layered bottom champagne waves.
class MemorialParchmentBackdropPainter extends CustomPainter {
  const MemorialParchmentBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Warm ivory parchment ground with a gentle luminous center.
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, -0.18),
          radius: 0.95,
          colors: const [
            AppColors.parchment,
            AppColors.cream,
          ],
        ).createShader(Offset.zero & size),
    );

    // 2. Soft diagonal tone-on-tone silk swell on the upper/right side.
    final rightRibbon = Path()
      ..moveTo(w * 0.36, h)
      ..cubicTo(w * 0.62, h * 0.84, w * 0.84, h * 0.60, w, h * 0.34)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(
      rightRibbon,
      Paint()..color = AppColors.sandBorder.withValues(alpha: 0.42),
    );

    final lowerRightSwell = Path()
      ..moveTo(w * 0.56, h)
      ..cubicTo(w * 0.76, h * 0.86, w * 0.90, h * 0.74, w, h * 0.62)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(
      lowerRightSwell,
      Paint()..color = AppColors.archChampagne.withValues(alpha: 0.18),
    );

    // 3. Soft diagonal tone-on-tone silk swell on the left side.
    final leftRibbon = Path()
      ..moveTo(0, h * 0.48)
      ..cubicTo(w * 0.14, h * 0.62, w * 0.28, h * 0.80, w * 0.42, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      leftRibbon,
      Paint()..color = AppColors.sandBorder.withValues(alpha: 0.32),
    );

    // 4. Layered sweeping bottom waves.
    final backWave = Path()
      ..moveTo(0, h * 0.86)
      ..cubicTo(w * 0.28, h * 0.95, w * 0.66, h * 0.96, w, h * 0.83)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      backWave,
      Paint()..color = AppColors.archChampagne.withValues(alpha: 0.30),
    );

    final frontWave = Path()
      ..moveTo(0, h * 0.90)
      ..cubicTo(w * 0.30, h * 0.99, w * 0.70, h * 0.95, w, h * 0.87)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      frontWave,
      Paint()..color = AppColors.archChampagne.withValues(alpha: 0.44),
    );

    // Smooth feather into AppColors.cream at the very bottom edge so the
    // Story section below joins seamlessly with no harsh seam.
    final fadeRect = Rect.fromLTRB(0, h * 0.92, w, h);
    canvas.drawRect(
      fadeRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.cream.withValues(alpha: 0.0),
            AppColors.cream.withValues(alpha: 0.55),
            AppColors.cream,
          ],
          stops: const [0.0, 0.55, 1.0],
        ).createShader(fadeRect),
    );
  }

  @override
  bool shouldRepaint(covariant MemorialParchmentBackdropPainter oldDelegate) =>
      false;
}

/// Shared botanical leaf painter for the memorial hero wreath & corner blooms.
void _drawWreathLeaf(
  Canvas canvas,
  Offset origin,
  double length,
  double angle,
  bool isOlive,
) {
  final w = length * 0.30;
  canvas.save();
  canvas.translate(origin.dx, origin.dy);
  canvas.rotate(angle);

  final upperColors = isOlive
      ? const [AppColors.iconBgOlive, AppColors.leafSage]
      : const [AppColors.medallionGoldDeep, AppColors.medallionGoldLight];
  final lowerColors = isOlive
      ? const [AppColors.sage, AppColors.leafDeep]
      : const [AppColors.gold, AppColors.paleGold];

  final upper = Path()
    ..moveTo(0, 0)
    ..cubicTo(length * 0.28, -w, length * 0.72, -w * 0.72, length, 0)
    ..close();
  canvas.drawPath(
    upper,
    Paint()
      ..shader = LinearGradient(
        colors: upperColors,
      ).createShader(Rect.fromLTWH(0, -w, length, w)),
  );

  final lower = Path()
    ..moveTo(0, 0)
    ..cubicTo(length * 0.28, w, length * 0.72, w * 0.72, length, 0)
    ..close();
  canvas.drawPath(
    lower,
    Paint()
      ..shader = LinearGradient(
        colors: lowerColors,
      ).createShader(Rect.fromLTWH(0, 0, length, w)),
  );

  canvas.drawLine(
    const Offset(2, 0),
    Offset(length * 0.84, 0),
    Paint()
      ..color = (isOlive ? AppColors.leafPale : AppColors.paper)
          .withValues(alpha: 0.55)
      ..strokeWidth = 0.7
      ..strokeCap = StrokeCap.round,
  );

  canvas.restore();
}

/// Shared 6-petal white lily painter for the circular wreath & corner blooms.
void _drawWreathLily(
  Canvas canvas, {
  required Offset center,
  required double radius,
  required double rotation,
}) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.rotate(rotation);

  canvas.drawCircle(
    const Offset(0.5, 3),
    radius * 0.70,
    Paint()
      ..color = AppColors.warmMid.withValues(alpha: 0.14)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
  );

  for (var i = 0; i < 3; i++) {
    _drawWreathLilyPetal(
      canvas,
      angle: (math.pi / 3) + i * (math.pi * 2 / 3),
      length: radius * 0.94,
      width: radius * 0.42,
      isFront: false,
    );
  }
  for (var i = 0; i < 3; i++) {
    _drawWreathLilyPetal(
      canvas,
      angle: i * (math.pi * 2 / 3),
      length: radius,
      width: radius * 0.45,
      isFront: true,
    );
  }

  // Warm golden-olive throat glow.
  canvas.drawCircle(
    Offset.zero,
    radius * 0.26,
    Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.flowerHeart.withValues(alpha: 0.82),
          AppColors.paleGold.withValues(alpha: 0.35),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(center: Offset.zero, radius: radius * 0.26),
      ),
  );

  final stamenPaint = Paint()
    ..color = AppColors.goldInk
    ..style = PaintingStyle.stroke
    ..strokeWidth = (radius * 0.032).clamp(0.85, 1.25)
    ..strokeCap = StrokeCap.round;
  final antherPaint = Paint()..color = AppColors.amber;

  for (var i = 0; i < 5; i++) {
    final a = -1.55 + i * 0.56;
    final tip = Offset(
      math.cos(a) * radius * 0.44,
      math.sin(a) * radius * 0.44,
    );
    final ctrl = Offset(
      math.cos(a - 0.16) * radius * 0.24,
      math.sin(a - 0.16) * radius * 0.24,
    );
    final p = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(ctrl.dx, ctrl.dy, tip.dx, tip.dy);
    canvas.drawPath(p, stamenPaint);

    canvas.save();
    canvas.translate(tip.dx, tip.dy);
    canvas.rotate(a + 0.45);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: (radius * 0.11).clamp(2.6, 4.4),
        height: (radius * 0.055).clamp(1.4, 2.2),
      ),
      antherPaint,
    );
    canvas.restore();
  }

  canvas.restore();
}

void _drawWreathLilyPetal(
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
      ..color = AppColors.waxDeep.withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.75,
  );

  canvas.drawLine(
    Offset(0, -length * 0.14),
    Offset(0, -length * 0.80),
    Paint()
      ..color = AppColors.paleGold.withValues(alpha: 0.65)
      ..strokeWidth = 0.8
      ..strokeCap = StrokeCap.round,
  );

  canvas.restore();
}

/// Paints symmetrical botanical clusters of white lilies, buds, and olive-green
/// leaf sprigs flanking both lower sides of the portrait arch.
class SymmetricalArchLiliesPainter extends CustomPainter {
  const SymmetricalArchLiliesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // Draw left cluster directly.
    _paintHalfCluster(canvas, size, mirrored: false);
    // Draw mirrored right cluster symmetrically.
    _paintHalfCluster(canvas, size, mirrored: true);
  }

  void _paintHalfCluster(Canvas canvas, Size size, {required bool mirrored}) {
    canvas.save();
    if (mirrored) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }

    // 1. Delicate rising olive-green twig & leaves behind the lily.
    final stemPaint = Paint()
      ..color = AppColors.iconBgOlive
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    final twig = Path()
      ..moveTo(76, 186)
      ..cubicTo(64, 152, 60, 126, 62, 96);
    canvas.drawPath(twig, stemPaint);

    // Small rising leaves along twig.
    _drawLeaf(canvas, const Offset(62, 102), 18, -1.65);
    _drawLeaf(canvas, const Offset(61, 120), 20, -2.35);
    _drawLeaf(canvas, const Offset(63, 126), 19, -0.95);
    _drawLeaf(canvas, const Offset(65, 146), 22, -2.45);
    _drawLeaf(canvas, const Offset(72, 148), 20, -0.75);

    // Larger olive leaves fanning behind the white lily.
    _drawLeaf(canvas, const Offset(66, 174), 40, -2.25);
    _drawLeaf(canvas, const Offset(56, 192), 46, -2.90);
    _drawLeaf(canvas, const Offset(64, 212), 40, 2.55);
    _drawLeaf(canvas, const Offset(104, 216), 34, -0.42);
    _drawLeaf(canvas, const Offset(106, 224), 30, 0.18);

    // 2. Soft cream lily bud rising diagonally above the bloom.
    _drawLilyBud(canvas, const Offset(78, 166), 38, -0.92);
    _drawLilyBud(canvas, const Offset(108, 222), 24, 0.35);

    // 3. Secondary small delicate sprig toward the far left edge.
    final sideTwig = Path()
      ..moveTo(58, 206)
      ..quadraticBezierTo(38, 214, 20, 232);
    canvas.drawPath(sideTwig, stemPaint);
    _drawLeaf(canvas, const Offset(42, 212), 14, -2.65);
    _drawLeaf(canvas, const Offset(30, 222), 13, 2.35);

    // 4. Primary radiant 6-petal white lily centered on the lower-left arch edge.
    _drawWhiteLily(
      canvas,
      center: const Offset(78, 200),
      radius: 46,
      rotation: -0.08,
    );

    canvas.restore();
  }

  void _drawLeaf(Canvas canvas, Offset origin, double length, double angle) {
    final w = length * 0.30;
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.rotate(angle);

    final upper = Path()
      ..moveTo(0, 0)
      ..cubicTo(length * 0.28, -w, length * 0.72, -w * 0.72, length, 0)
      ..close();
    canvas.drawPath(
      upper,
      Paint()
        ..shader = const LinearGradient(
          colors: [AppColors.iconBgOlive, AppColors.leafSage],
        ).createShader(Rect.fromLTWH(0, -w, length, w)),
    );

    final lower = Path()
      ..moveTo(0, 0)
      ..cubicTo(length * 0.28, w, length * 0.72, w * 0.72, length, 0)
      ..close();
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
        ..strokeWidth = 0.75
        ..strokeCap = StrokeCap.round,
    );

    canvas.restore();
  }

  void _drawLilyBud(Canvas canvas, Offset base, double length, double angle) {
    final w = length * 0.26;
    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.rotate(angle);

    final bud = Path()
      ..moveTo(0, 0)
      ..cubicTo(length * 0.25, -w, length * 0.75, -w * 0.8, length, 0)
      ..cubicTo(length * 0.75, w * 0.8, length * 0.25, w, 0, 0)
      ..close();
    canvas.drawPath(
      bud,
      Paint()
        ..shader = const LinearGradient(
          colors: [AppColors.gold, AppColors.goldLight, AppColors.petalWhite],
        ).createShader(Rect.fromLTWH(0, -w, length, w * 2)),
    );
    canvas.drawPath(
      bud,
      Paint()
        ..color = AppColors.warmBorder.withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7,
    );
    canvas.restore();
  }

  void _drawWhiteLily(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required double rotation,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);

    // Subtle soft shadow behind bloom.
    canvas.drawCircle(
      const Offset(1, 4),
      radius * 0.74,
      Paint()
        ..color = AppColors.warmMid.withValues(alpha: 0.13)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );

    // 3 back petals.
    for (var i = 0; i < 3; i++) {
      _drawLilyPetal(
        canvas,
        angle: (math.pi / 3) + i * (math.pi * 2 / 3),
        length: radius * 0.94,
        width: radius * 0.42,
        isFront: false,
      );
    }

    // 3 front overlapping petals.
    for (var i = 0; i < 3; i++) {
      _drawLilyPetal(
        canvas,
        angle: i * (math.pi * 2 / 3),
        length: radius,
        width: radius * 0.45,
        isFront: true,
      );
    }

    // Warm golden-olive throat glow.
    canvas.drawCircle(
      Offset.zero,
      radius * 0.25,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.flowerHeart.withValues(alpha: 0.78),
            AppColors.paleGold.withValues(alpha: 0.35),
            Colors.transparent,
          ],
        ).createShader(
          Rect.fromCircle(center: Offset.zero, radius: radius * 0.25),
        ),
    );

    // 5 curved stamens with warm amber anthers.
    final stamenPaint = Paint()
      ..color = AppColors.goldInk
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15
      ..strokeCap = StrokeCap.round;
    final antherPaint = Paint()..color = AppColors.amber;

    for (var i = 0; i < 5; i++) {
      final a = -1.6 + i * 0.56;
      final tip = Offset(
        math.cos(a) * radius * 0.44,
        math.sin(a) * radius * 0.44,
      );
      final ctrl = Offset(
        math.cos(a - 0.16) * radius * 0.24,
        math.sin(a - 0.16) * radius * 0.24,
      );
      final p = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(ctrl.dx, ctrl.dy, tip.dx, tip.dy);
      canvas.drawPath(p, stamenPaint);

      canvas.save();
      canvas.translate(tip.dx, tip.dy);
      canvas.rotate(a + 0.45);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: 4.4, height: 2.2),
        antherPaint,
      );
      canvas.restore();
    }

    canvas.restore();
  }

  void _drawLilyPetal(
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
        ..color = AppColors.waxDeep.withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );

    canvas.drawLine(
      Offset(0, -length * 0.14),
      Offset(0, -length * 0.80),
      Paint()
        ..color = AppColors.paleGold.withValues(alpha: 0.7)
        ..strokeWidth = 0.85
        ..strokeCap = StrokeCap.round,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant SymmetricalArchLiliesPainter oldDelegate) =>
      false;
}
