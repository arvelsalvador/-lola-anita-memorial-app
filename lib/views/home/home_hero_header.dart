part of 'home_page.dart';

/// Editorial arched-niche memorial hero on our unified warm parchment ground
/// (`AppColors.cream` / `#F6EFE6`): double-rimmed champagne arch framing
/// Nanay Anita's transparent cutout, symmetrical white lilies & olive-green
/// sprigs flanking the lower arch, dark-espresso `SA MAHAL ♥ NA ALAALA` pill,
/// 2-line italic PlayfairDisplay name, outlined calendar years pill, italic
/// tagline quote, and a delicate bottom botanical sprig divider.
class LolaHeroHeader extends StatelessWidget {
  const LolaHeroHeader({super.key, required this.model, this.onTap});

  final HomeModel model;
  final VoidCallback? onTap;

  static const _serifFallback = ['Times New Roman', 'serif'];

  ({String left, String right}) _splitHeader(LanguageProvider lang) {
    if (lang.isEnglish) {
      return (left: 'IN LOVING', right: 'MEMORY');
    }
    if (lang.isBicol) {
      return (left: 'SA MAHAL', right: 'NA PAGROMDOM');
    }
    return (left: 'SA MAHAL', right: 'NA ALAALA');
  }

  ({String line1, String line2}) _splitName() {
    if (model.name.trim().toLowerCase() == 'anita daiz lumbao') {
      return (line1: 'Anita', line2: 'Daiz Lumbao');
    }
    final parts = model.name.trim().split(RegExp(r'\s+'));
    if (parts.length <= 2) {
      return (line1: model.name, line2: '');
    }
    return (
      line1: parts.take(2).join(' '),
      line2: parts.skip(2).join(' '),
    );
  }

  String _formattedTagline(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    final withPeriod = trimmed.endsWith('.') ? trimmed : '$trimmed.';
    return '\u201C$withPeriod\u201D';
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final header = _splitHeader(lang);
    final name = _splitName();
    final tagline = _formattedTagline(lang.t('hero_tagline'));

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
                  // Soft warm parchment background with whisper-subtle tone-on-tone
                  // silk curves.
                  CustomPaint(
                    size: Size(w, h),
                    painter: const _SoftParchmentCurvesPainter(),
                  ),

                  Center(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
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
                                // ── Arched portrait niche + flanking white lilies ─
                                Semantics(
                                  label: lang.t('hero_portrait_label', {
                                    'name': model.name,
                                  }),
                                  image: true,
                                  child: const _ArchedPortraitWithLilies(),
                                ),

                                const SizedBox(height: 6),

                                // ── ── [ SA MAHAL ♥ NA ALAALA ] ── ──────────────
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 42,
                                      height: 0.9,
                                      color: AppColors.warmBorder,
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 18,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.sage,
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            header.left,
                                            style: const TextStyle(
                                              fontFamily: 'Inter',
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w500,
                                              letterSpacing: 1.8,
                                              color: AppColors.linen,
                                            ),
                                          ),
                                          const Padding(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 7,
                                            ),
                                            child: Icon(
                                              Icons.favorite_rounded,
                                              size: 13.5,
                                              color: AppColors.linen,
                                            ),
                                          ),
                                          Text(
                                            header.right,
                                            style: const TextStyle(
                                              fontFamily: 'Inter',
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w500,
                                              letterSpacing: 1.8,
                                              color: AppColors.linen,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      width: 42,
                                      height: 0.9,
                                      color: AppColors.warmBorder,
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 10),

                                // ── 2-line italic serif name ─────────────────────
                                Semantics(
                                  header: true,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        name.line1,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontFamily: 'PlayfairDisplay',
                                          fontFamilyFallback: _serifFallback,
                                          fontSize: 48,
                                          fontWeight: FontWeight.w700,
                                          height: 1.02,
                                          letterSpacing: -0.2,
                                          color: AppColors.warmDark,
                                        ),
                                      ),
                                      if (name.line2.isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        Text(
                                          name.line2,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            fontFamily: 'PlayfairDisplay',
                                            fontFamilyFallback: _serifFallback,
                                            fontSize: 33,
                                            fontWeight: FontWeight.w400,
                                            height: 1.12,
                                            color: AppColors.warmMid,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),

                                const SizedBox(height: 14),

                                // ── Outlined calendar years pill ─────────────────
                                Semantics(
                                  label: lang.t('hero_years_label', {
                                    'birth': '${model.birthYear}',
                                    'passing': '${model.passingYear}',
                                  }),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 22,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.parchment.withValues(
                                        alpha: 0.72,
                                      ),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: AppColors.muted,
                                        width: 1.0,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.calendar_today_outlined,
                                          size: 16,
                                          color: AppColors.warmDeep,
                                        ),
                                        const SizedBox(width: 10),
                                        Text(
                                          '${model.birthYear}  \u2013  ${model.passingYear}',
                                          style: const TextStyle(
                                            fontFamily: 'Inter',
                                            fontSize: 16.5,
                                            fontWeight: FontWeight.w600,
                                            letterSpacing: 1.3,
                                            color: AppColors.warmDark,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 14),

                                // ── Italic serif tagline quote ───────────────────
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                  ),
                                  child: Text(
                                    tagline,
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: 'PlayfairDisplay',
                                      fontFamilyFallback: _serifFallback,
                                      fontStyle: FontStyle.italic,
                                      fontSize: 17.5,
                                      fontWeight: FontWeight.w400,
                                      height: 1.38,
                                      color: AppColors.warmDark,
                                    ),
                                  ),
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

/// Centered double-rimmed champagne arch holding Nanay Anita's transparent
/// cutout portrait, flanked symmetrically on the lower left and lower right
/// by painted botanical white lilies, buds, and olive-green sprigs.
class _ArchedPortraitWithLilies extends StatelessWidget {
  const _ArchedPortraitWithLilies();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 376,
      height: 248,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          // 1. Double-rimmed Roman arch backdrop.
          Positioned(
            top: 4,
            child: CustomPaint(
              size: const Size(224, 224),
              painter: const _ArchNichePainter(),
            ),
          ),

          // 2. Nanay Anita's authentic transparent cutout centered inside the
          // arch, softly fading at her lower chest into AppColors.cream.
          Positioned(
            top: 14,
            child: SizedBox(
              width: 214,
              height: 228,
              child: ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (bounds) => const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.white,
                    AppColors.white,
                    Colors.transparent,
                  ],
                  stops: [0.0, 0.74, 1.0],
                ).createShader(bounds),
                child: Image.asset(
                  AppAssets.nanayHeroCutout,
                  fit: BoxFit.contain,
                  alignment: Alignment.topCenter,
                  filterQuality: FilterQuality.high,
                  errorBuilder: (_, _, _) => Image.asset(
                    AppAssets.nanayPortrait,
                    fit: BoxFit.cover,
                    alignment: const Alignment(0, -0.22),
                    filterQuality: FilterQuality.high,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          ),

          // 3. Symmetrical left & right botanical white lilies + olive leaves
          // framing the lower sides of the arch.
          const Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: SymmetricalArchLiliesPainter(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Whisper-subtle tone-on-tone warm parchment silk swells & layered bottom
/// waves across `AppColors.cream` (matching the Huling Araw backdrop).
class _SoftParchmentCurvesPainter extends CustomPainter {
  const _SoftParchmentCurvesPainter();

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

    // Gentle layered champagne waves sweeping across the lower hero.
    final backWave = Path()
      ..moveTo(0, h * 0.82)
      ..cubicTo(w * 0.28, h * 0.90, w * 0.68, h * 0.80, w, h * 0.73)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      backWave,
      Paint()..color = AppColors.archChampagne.withValues(alpha: 0.24),
    );

    final frontWave = Path()
      ..moveTo(0, h * 0.86)
      ..cubicTo(w * 0.34, h * 0.93, w * 0.72, h * 0.87, w, h * 0.80)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      frontWave,
      Paint()..color = AppColors.archChampagne.withValues(alpha: 0.34),
    );

    // Smooth bottom feather into AppColors.cream so the waves stay visible
    // while melting seamlessly into the Story section below with no hard edge.
    final fadeRect = Rect.fromLTRB(0, h * 0.84, w, h);
    canvas.drawRect(
      fadeRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.cream.withValues(alpha: 0.0),
            AppColors.cream.withValues(alpha: 0.35),
            AppColors.cream.withValues(alpha: 0.78),
            AppColors.cream,
          ],
          stops: const [0.0, 0.38, 0.74, 1.0],
        ).createShader(fadeRect),
    );
  }

  @override
  bool shouldRepaint(covariant _SoftParchmentCurvesPainter oldDelegate) =>
      false;
}

/// Paints the tall double-rimmed champagne arch behind Nanay Anita.
class _ArchNichePainter extends CustomPainter {
  const _ArchNichePainter();

  Path _archPath(Rect r) {
    final radius = r.width / 2;
    return Path()
      ..moveTo(r.left, r.bottom)
      ..lineTo(r.left, r.top + radius)
      ..arcTo(
        Rect.fromLTWH(r.left, r.top, r.width, r.width),
        math.pi,
        math.pi,
        false,
      )
      ..lineTo(r.right, r.bottom)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final outerRect = Rect.fromLTWH(2, 2, size.width - 4, size.height - 2);
    final innerRect = Rect.fromLTWH(7, 7, size.width - 14, size.height - 7);

    // Soft warm champagne-to-cream gradient fill inside the arch.
    final innerPath = _archPath(innerRect);
    canvas.drawPath(
      innerPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.archChampagne,
            AppColors.goldLight,
            AppColors.cream,
          ],
          stops: [0.0, 0.58, 1.0],
        ).createShader(innerRect),
    );

    // Soft luminous radial glow behind her head inside the arch.
    canvas.save();
    canvas.clipPath(innerPath);
    canvas.drawCircle(
      Offset(size.width / 2, size.height * 0.44),
      size.width * 0.44,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.paper.withValues(alpha: 0.72),
            AppColors.paper.withValues(alpha: 0.0),
          ],
        ).createShader(
          Rect.fromCircle(
            center: Offset(size.width / 2, size.height * 0.44),
            radius: size.width * 0.44,
          ),
        ),
    );
    canvas.restore();

    // Inner bright ivory arch stroke.
    canvas.drawPath(
      _archPath(innerRect),
      Paint()
        ..color = AppColors.paper
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // Outer delicate warm-tan arch outline (faded cleanly at the bottom).
    final outerStrokePath = Path()
      ..moveTo(outerRect.left, outerRect.bottom - 24)
      ..lineTo(outerRect.left, outerRect.top + outerRect.width / 2)
      ..arcTo(
        Rect.fromLTWH(
          outerRect.left,
          outerRect.top,
          outerRect.width,
          outerRect.width,
        ),
        math.pi,
        math.pi,
        false,
      )
      ..lineTo(outerRect.right, outerRect.bottom - 24);
    canvas.drawPath(
      outerStrokePath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.warmBorder,
            AppColors.warmBorder.withValues(alpha: 0.85),
            AppColors.warmBorder.withValues(alpha: 0.0),
          ],
          stops: const [0.0, 0.72, 1.0],
        ).createShader(outerRect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _ArchNichePainter oldDelegate) => false;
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
