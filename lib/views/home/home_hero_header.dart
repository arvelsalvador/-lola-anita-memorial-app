part of 'home_page.dart';

/// Botanical memorial hero matching the warm ivory card design:
/// sweeping tone-on-tone parchment waves, curved olive-sage
/// `• SA MAHAL NA ALAALA •` arc header, arched champagne portrait niche of
/// Nanay Anita flanked by symmetrical white lilies and olive sprigs,
/// PlayfairDisplay name, olive-outlined `1940 • 2025` pill, heart divider,
/// two-line italic memorial quote, and diamond divider.
class NanayAnitaHeroHeader extends StatelessWidget {
  const NanayAnitaHeroHeader({
    super.key,
    required this.model,
    this.onTap,
    this.showBackdrop = false,
    this.entrance,
  });

  final HomeModel model;
  final VoidCallback? onTap;
  final bool showBackdrop;

  /// Optional shared homepage entrance animation. When provided, the hero's
  /// medallion, identity, and quote settle in as one coordinated wave; when
  /// omitted (e.g. on [EntryPage] or standalone tests), renders immediately.
  final Animation<double>? entrance;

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

        if (showBackdrop && Responsive.isDesktop(context)) {
          return _buildDesktopHomeHero(
            context,
            width: w,
            height: h,
            lang: lang,
            arcTitle: arcTitle,
            quote: quote,
          );
        }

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
                  if (showBackdrop)
                    CustomPaint(
                      size: Size(w, h),
                      painter: MemorialParchmentBackdropPainter(
                        fadeSides: Responsive.isDesktop(context),
                      ),
                    ),

                  Center(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 64, 20, 18),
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
                                // ── Lead: curved arc header + lily arch ────────
                                PageEntranceBeat(
                                  animation: entrance,
                                  begin: 0.06,
                                  end: 0.68,
                                  offsetY: 30,
                                  beginScale: 0.9,
                                  child: SizedBox(
                                    width: 344,
                                    height: 256,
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
                                          top: 28,
                                          child: Semantics(
                                            label: lang.t('hero_portrait_label', {
                                              'name': model.name,
                                            }),
                                            image: true,
                                            child:
                                                const _ArchedPortraitWithLilies(),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 12),

                                // ── Support 1: bold serif name + years pill ────
                                PageEntranceBeat(
                                  animation: entrance,
                                  begin: 0.24,
                                  end: 0.82,
                                  offsetY: 22,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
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
                                              fontFamilyFallback:
                                                  _serifFallback,
                                              fontSize: 40,
                                              fontWeight: FontWeight.w700,
                                              height: 1.1,
                                              letterSpacing: 0.1,
                                              color: AppColors.warmDeep,
                                            ),
                                          ),
                                        ),
                                      ),

                                      const SizedBox(height: 14),

                                      // Olive-outlined years pill (1940 • 2025)
                                      Semantics(
                                        label: lang.t('hero_years_label', {
                                          'birth': '${model.birthYear}',
                                          'passing': '${model.passingYear}',
                                        }),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 30,
                                            vertical: 7,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.paper,
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            border: Border.all(
                                              color: AppColors.cardOutline,
                                              width: 1.4,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                '${model.birthYear}',
                                                style: const TextStyle(
                                                  fontFamily: 'Inter',
                                                  fontSize: 21,
                                                  fontWeight: FontWeight.w500,
                                                  letterSpacing: 1.6,
                                                  height: 1.15,
                                                  color: AppColors.warmDark,
                                                ),
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 14,
                                                    ),
                                                child: Container(
                                                  width: 5.5,
                                                  height: 5.5,
                                                  decoration:
                                                      const BoxDecoration(
                                                        color: AppColors.sage,
                                                        shape: BoxShape.circle,
                                                      ),
                                                ),
                                              ),
                                              Text(
                                                '${model.passingYear}',
                                                style: const TextStyle(
                                                  fontFamily: 'Inter',
                                                  fontSize: 21,
                                                  fontWeight: FontWeight.w500,
                                                  letterSpacing: 1.6,
                                                  height: 1.15,
                                                  color: AppColors.warmDark,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(height: 22),

                                // ── Support 2: two-part memorial quote ─────────
                                PageEntranceBeat(
                                  animation: entrance,
                                  begin: 0.40,
                                  end: 1.0,
                                  offsetY: 18,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (quote.line1.isNotEmpty)
                                          ConstrainedBox(
                                            constraints: const BoxConstraints(
                                              maxWidth: 320,
                                            ),
                                            child: Text(
                                              quote.line1,
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(
                                                fontFamily: 'PlayfairDisplay',
                                                fontFamilyFallback:
                                                    _serifFallback,
                                                fontSize: 21,
                                                fontWeight: FontWeight.w400,
                                                height: 1.32,
                                                color: AppColors.warmDark,
                                              ),
                                            ),
                                          ),
                                        if (quote.line1.isNotEmpty &&
                                            quote.line2.isNotEmpty) ...[
                                          const SizedBox(height: 12),
                                          Container(
                                            width: 22,
                                            height: 1.6,
                                            decoration: BoxDecoration(
                                              color: AppColors.sage.withValues(
                                                alpha: 0.75,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(1),
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                        ],
                                        if (quote.line2.isNotEmpty)
                                          Text(
                                            quote.line2,
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                              fontFamily: 'Inter',
                                              fontSize: 14.5,
                                              fontWeight: FontWeight.w400,
                                              height: 1.35,
                                              color: AppColors.warmMid,
                                            ),
                                          ),
                                      ],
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

  Widget _buildDesktopHomeHero(
    BuildContext context, {
    required double width,
    required double height,
    required LanguageProvider lang,
    required String arcTitle,
    required ({String line1, String line2}) quote,
  }) {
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
              CustomPaint(
                size: Size(width, height),
                painter: const MemorialParchmentBackdropPainter(
                  fadeSides: true,
                ),
              ),
              Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: Responsive.contentMaxWidth(context),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: Responsive.horizontalPadding(context),
                      vertical: 24,
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 22,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.paper,
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: AppColors.gold.withValues(alpha: 0.28),
                          width: 0.8,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.warmDark.withValues(alpha: 0.07),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 5,
                            child: PageEntranceBeat(
                              animation: entrance,
                              begin: 0.06,
                              end: 0.68,
                              offsetY: 18,
                              beginScale: 0.96,
                              child: SizedBox(
                                width: 344,
                                height: 256,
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
                                      top: 28,
                                      child: Semantics(
                                        label: lang.t('hero_portrait_label', {
                                          'name': model.name,
                                        }),
                                        image: true,
                                        child:
                                            const _ArchedPortraitWithLilies(),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 28),
                          Expanded(
                            flex: 6,
                            child: PageEntranceBeat(
                              animation: entrance,
                              begin: 0.24,
                              end: 0.94,
                              offsetY: 16,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Semantics(
                                    header: true,
                                    child: Text(
                                      model.name,
                                      maxLines: 1,
                                      softWrap: false,
                                      overflow: TextOverflow.visible,
                                      style: const TextStyle(
                                        fontFamily: 'PlayfairDisplay',
                                        fontFamilyFallback: _serifFallback,
                                        fontSize: 42,
                                        fontWeight: FontWeight.w700,
                                        height: 1.12,
                                        letterSpacing: -0.5,
                                        color: AppColors.warmDeep,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  Semantics(
                                    label: lang.t('hero_years_label', {
                                      'birth': '${model.birthYear}',
                                      'passing': '${model.passingYear}',
                                    }),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.parchment,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: AppColors.cardOutline,
                                          width: 1,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            '${model.birthYear}',
                                            style: const TextStyle(
                                              fontFamily: 'Inter',
                                              fontSize: 16,
                                              fontWeight: FontWeight.w500,
                                              letterSpacing: 1.1,
                                              color: AppColors.warmDark,
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                            ),
                                            child: Container(
                                              width: 5,
                                              height: 5,
                                              decoration: const BoxDecoration(
                                                color: AppColors.sage,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                          ),
                                          Text(
                                            '${model.passingYear}',
                                            style: const TextStyle(
                                              fontFamily: 'Inter',
                                              fontSize: 16,
                                              fontWeight: FontWeight.w500,
                                              letterSpacing: 1.1,
                                              color: AppColors.warmDark,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  const OrnamentDivider(
                                    lineLength: 34,
                                    lineAlpha: 0.32,
                                    gap: 9,
                                    center: OrnamentCenter.diamond,
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 2,
                                        height: 52,
                                        margin: const EdgeInsets.only(
                                          top: 3,
                                          right: 14,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.sage.withValues(
                                            alpha: 0.55,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            2,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            if (quote.line1.isNotEmpty)
                                              Text(
                                                quote.line1,
                                                textAlign: TextAlign.left,
                                                style: const TextStyle(
                                                  fontFamily: 'PlayfairDisplay',
                                                  fontFamilyFallback:
                                                      _serifFallback,
                                                  fontSize: 22,
                                                  fontWeight: FontWeight.w400,
                                                  height: 1.34,
                                                  color: AppColors.warmDark,
                                                ),
                                              ),
                                            if (quote.line2.isNotEmpty) ...[
                                              const SizedBox(height: 8),
                                              Text(
                                                quote.line2,
                                                textAlign: TextAlign.left,
                                                style: const TextStyle(
                                                  fontFamily: 'Inter',
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w400,
                                                  height: 1.5,
                                                  color: AppColors.warmMid,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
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
  }
}

/// Curved uppercase serif header (`• SA MAHAL NA ALAALA •`) hugging the top
/// of the circular portrait medallion.
class _CurvedHeroArcText extends StatefulWidget {
  const _CurvedHeroArcText({required this.text, required this.color});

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

/// Double-rimmed arched champagne portrait frame of Nanay Anita with crisp
/// base trim and symmetrical white lilies and olive leaf sprigs flanking both
/// lower corners.
class _ArchedPortraitWithLilies extends StatelessWidget {
  const _ArchedPortraitWithLilies();

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        width: 336,
        height: 224,
        child: FittedBox(
          fit: BoxFit.contain,
          child: SizedBox(
            width: 376,
            height: 248,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.topCenter,
              children: [
                // 1. Complete double-rimmed champagne arch frame with closed base.
                const Positioned(
                  top: 4,
                  child: CustomPaint(
                    size: Size(224, 224),
                    painter: _HeroArchNichePainter(),
                  ),
                ),

                // 2. Nanay Anita's portrait clipped cleanly inside the inner arch.
                Positioned(
                  top: 13,
                  child: ClipPath(
                    clipper: const _HeroInnerArchClipper(),
                    child: SizedBox(
                      width: 206,
                      height: 206,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Image.asset(
                          AppAssets.nanayHeroCutout,
                          fit: BoxFit.contain,
                          alignment: Alignment.bottomCenter,
                          cacheWidth: ImageDecode.width(206, context),
                          gaplessPlayback: true,
                          filterQuality: FilterQuality.medium,
                          errorBuilder: (_, _, _) => Image.asset(
                            AppAssets.nanayPortrait,
                            fit: BoxFit.cover,
                            alignment: const Alignment(0, -0.22),
                            cacheWidth: ImageDecode.width(206, context),
                            gaplessPlayback: true,
                            filterQuality: FilterQuality.medium,
                            errorBuilder: (_, _, _) => const SizedBox.shrink(),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // 3. Symmetrical white lilies, buds, and rising olive leaf sprigs.
                const Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(painter: SymmetricalArchLiliesPainter()),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroInnerArchClipper extends CustomClipper<Path> {
  const _HeroInnerArchClipper();

  @override
  Path getClip(Size size) {
    final radius = size.width / 2;
    return Path()
      ..moveTo(0, size.height)
      ..lineTo(0, radius)
      ..arcTo(
        Rect.fromLTWH(0, 0, size.width, size.width),
        math.pi,
        math.pi,
        false,
      )
      ..lineTo(size.width, size.height)
      ..close();
  }

  @override
  bool shouldReclip(covariant _HeroInnerArchClipper oldClipper) => false;
}

/// Paints the complete closed double-rimmed arch frame: outer warm hairline
/// border, crisp ivory gap, and warm champagne inner arch niche with soft
/// luminous glow.
class _HeroArchNichePainter extends CustomPainter {
  const _HeroArchNichePainter();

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
    final outerRect = Rect.fromLTWH(2, 2, size.width - 4, size.height - 4);
    final innerRect = Rect.fromLTWH(9, 9, size.width - 18, size.height - 18);

    // 1. Clean ivory outer arch mat so the double-rim gap reads crisply.
    final outerPath = _archPath(outerRect);
    canvas.drawPath(outerPath, Paint()..color = AppColors.paper);

    // 2. Warm champagne-to-ivory inner arch fill.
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
            AppColors.parchment,
          ],
          stops: [0.0, 0.56, 1.0],
        ).createShader(innerRect),
    );

    // 3. Soft luminous glow behind Nanay Anita inside the arch.
    final glowRadius = size.width * 0.44;
    canvas.save();
    canvas.clipPath(innerPath);
    canvas.drawCircle(
      Offset(size.width / 2, size.height * 0.44),
      glowRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.paper.withValues(alpha: 0.72),
            AppColors.paper.withValues(alpha: 0.0),
          ],
        ).createShader(
          Rect.fromCircle(
            center: Offset(size.width / 2, size.height * 0.44),
            radius: glowRadius,
          ),
        ),
    );
    canvas.restore();

    // 4. Complete closed outer arch hairline border (top, sides, and flat base).
    canvas.drawPath(
      outerPath,
      Paint()
        ..color = AppColors.warmBorder.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeJoin = StrokeJoin.miter,
    );
  }

  @override
  bool shouldRepaint(covariant _HeroArchNichePainter oldDelegate) => false;
}

/// Paints the warm ivory parchment backdrop, soft diagonal silk ribbons,
/// and layered bottom champagne waves.
class MemorialParchmentBackdropPainter extends CustomPainter {
  final bool fadeSides;

  const MemorialParchmentBackdropPainter({this.fadeSides = false});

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
          colors: const [AppColors.parchment, AppColors.cream],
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

    if (fadeSides) {
      final clearCream = AppColors.cream.withValues(alpha: 0.0);
      canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..shader = LinearGradient(
            colors: [
              AppColors.cream,
              AppColors.cream,
              clearCream,
              clearCream,
              AppColors.cream,
              AppColors.cream,
            ],
            stops: const [0.0, 0.04, 0.12, 0.88, 0.96, 1.0],
          ).createShader(Offset.zero & size),
      );
    }
  }

  @override
  bool shouldRepaint(covariant MemorialParchmentBackdropPainter oldDelegate) =>
      oldDelegate.fadeSides != fadeSides;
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
        ..shader =
            RadialGradient(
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
              : const [AppColors.paleGold, AppColors.waxDrip, AppColors.paper],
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
