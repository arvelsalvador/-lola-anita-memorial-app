import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nanay_anita/core/constants/app_constants.dart';
import 'package:nanay_anita/core/constants/app_routes.dart';
import 'package:nanay_anita/core/localization/language_provider.dart';
import 'package:nanay_anita/core/ui/responsive.dart';
import 'package:nanay_anita/core/utils/guide_art_precache.dart';
import 'package:nanay_anita/core/utils/motion.dart';
import 'package:nanay_anita/core/utils/navigation.dart';
import 'package:nanay_anita/controllers/guide_controller.dart';
import 'package:nanay_anita/controllers/home_controller.dart';
import 'package:nanay_anita/models/home_model.dart';
import 'package:nanay_anita/views/home/home_page.dart';
import 'package:nanay_anita/views/splash/entry_page.dart';
import 'package:nanay_anita/data/visitors/visitor_repository.dart';
import 'package:nanay_anita/widgets/language_toggle.dart';

/// Splash screen shown on app launch. Always the first screen: after
/// [_autoAdvanceDelay] it advances on its own to the visitor form (name +
/// address) for a new device, or opens [AppRoutes.home] directly for a
/// remembered one. No tap is required.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  static const _autoAdvanceDelay = Duration(seconds: 3);

  bool _navigated = false;

  /// Visitor gate state: required name + address, asked once per device.
  /// Returning visitors (saved locally) skip the form entirely.
  final VisitorRepository _visitorRepo = const VisitorRepository();
  bool _hasVisitor = false;

  @override
  void initState() {
    super.initState();
    _autoAdvance();

    // Warm the guide and homepage hero artwork while the visitor is still on
    // the splash, so the hero portrait and mascot paint synchronously on their
    // first frame instead of hitching mid-transition.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      precacheGuideArt(context);
      precacheHomeHeroArt(context);
    });
  }

  /// Waits for both the [_autoAdvanceDelay] and the remember-me check, then
  /// leaves the splash automatically.
  Future<void> _autoAdvance() async {
    await Future.wait([
      Future<void>.delayed(_autoAdvanceDelay),
      _checkVisitor(),
    ]);
    _proceed();
  }

  /// Remember-me: returning devices go straight to home; new visitors get
  /// the form.
  Future<void> _checkVisitor() async {
    bool hasVisitor = false;
    try {
      hasVisitor = await _visitorRepo.hasVisitor().timeout(
        const Duration(seconds: 5),
      );
    } catch (_) {
      // Local prefs unreadable — treat as new visitor, still enterable
      // via the form. Never blocks.
      hasVisitor = false;
    }
    if (!mounted) return;
    setState(() {
      _hasVisitor = hasVisitor;
    });
    debugPrint('SplashGate: hasVisitor=$hasVisitor');
  }

  /// Leaves the splash: remembered devices enter straight away; everyone
  /// else gets the name/address form.
  void _proceed() {
    if (!mounted || _navigated) return;
    _navigated = true;
    final guideController = context.read<GuideController>();
    final hasEntered = guideController.hasEnteredInfo || _hasVisitor;
    if (hasEntered && !guideController.hasEnteredInfo) {
      guideController.setHasEnteredInfo(true);
    }
    final Widget target = hasEntered ? const HomePage() : const EntryPage();

    Navigator.of(context).pushReplacement(splashHandoffRoute(target));
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    // The form is a second step: it only appears after the splash advances
    // (and only once the local remember-me check has resolved). Returning
    // devices go straight to home instead (see _proceed).
    const grandmother = HomeController.grandmother;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Semantics(
        label: lang.t('app_title'),
        child: _SplashTitleHero(
          model: grandmother,
          duration: _autoAdvanceDelay,
        ),
      ),
    );
  }
}

/// Clean editorial splash screen: full-bleed warm parchment ground, floating
/// top-right language switcher, botanical `NA` monogram crest with curved
/// `• SA MAHAL NA ALAALA •` arc, centered "Nanay Anita" serif wordmark, full
/// name, soft `1940 ♥ 2025` pill, and a "Loading..." label above a progress bar
/// synced to the splash screen's [_autoAdvanceDelay] duration.
///
/// Respects OS reduced-motion via [animationsDisabled].
class _SplashTitleHero extends StatefulWidget {
  const _SplashTitleHero({
    required this.model,
    required this.duration,
  });

  final HomeModel model;
  final Duration duration;

  @override
  State<_SplashTitleHero> createState() => _SplashTitleHeroState();
}

class _SplashTitleHeroState extends State<_SplashTitleHero>
    with SingleTickerProviderStateMixin {
  static const _serifFallback = ['Times New Roman', 'serif'];

  late final AnimationController _controller;
  late final Animation<double> _crestFade;
  late final Animation<double> _titleFade;
  late final Animation<double> _nameFade;
  late final Animation<double> _yearsFade;
  late final Animation<double> _loaderFade;
  late final Animation<double> _progressFill;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    _crestFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.00, 0.24, curve: AppMotion.easeOut),
    );
    _titleFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.06, 0.30, curve: AppMotion.easeOut),
    );
    _nameFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.11, 0.35, curve: AppMotion.easeOut),
    );
    _yearsFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.16, 0.40, curve: AppMotion.easeOut),
    );
    _loaderFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.20, 0.44, curve: AppMotion.easeOut),
    );
    _progressFill = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.06, 0.98, curve: AppMotion.easeInOut),
    );

    if (animationsDisabled()) {
      _controller.value = 1.0;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _fadeRise({
    required BuildContext context,
    required Animation<double> animation,
    required Widget child,
    double offsetY = 10,
    double beginScale = 1.0,
  }) {
    if (AppMotion.reduceMotion(context)) {
      return FadeTransition(opacity: animation, child: child);
    }
    return FadeTransition(
      opacity: animation,
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, child) {
          final t = animation.value;
          Widget result = Transform.translate(
            offset: Offset(0, (1.0 - t) * offsetY),
            child: child,
          );
          if (beginScale != 1.0) {
            result = Transform.scale(
              scale: beginScale + (1.0 - beginScale) * t,
              alignment: Alignment.center,
              child: result,
            );
          }
          return result;
        },
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final isDesktop = Responsive.isDesktop(context);
    final isTablet = Responsive.isTablet(context);
    final model = widget.model;
    final arcTitle = lang.t('splash_subtitle').toUpperCase();

    final crestSize = isDesktop ? 236.0 : (isTablet ? 224.0 : 210.0);
    final titleSize = isDesktop ? 52.0 : (isTablet ? 46.0 : 42.0);
    final nameSize = isDesktop ? 19.0 : 17.5;
    final barWidth = isDesktop ? 240.0 : 204.0;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Serene warm ivory parchment ground with a soft sunlit center glow.
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, -0.08),
              radius: 0.95,
              colors: [
                AppColors.paper,
                AppColors.parchment,
                AppColors.cream,
              ],
              stops: [0.0, 0.55, 1.0],
            ),
          ),
        ),

        // Main vertical layout: top-right language switcher + centered splash block.
        SafeArea(
          child: Column(
            children: [
              // Top-right floating language switcher.
              Padding(
                padding: EdgeInsets.fromLTRB(
                  isDesktop ? 32 : 20,
                  isDesktop ? 20 : 14,
                  isDesktop ? 32 : 20,
                  0,
                ),
                child: const Align(
                  alignment: Alignment.centerRight,
                  child: LanguageToggle(),
                ),
              ),

              // Centered botanical crest, typography, and loading bar.
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(32, 0, 32, 28),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: MediaQuery.withClampedTextScaling(
                        maxScaleFactor: 1.15,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // ── Botanical NA Monogram Crest ──────────────
                            _fadeRise(
                              context: context,
                              animation: _crestFade,
                              offsetY: 12,
                              beginScale: 0.97,
                              child: _SplashBotanicalCrest(
                                size: crestSize,
                                arcText: arcTitle,
                              ),
                            ),

                            const SizedBox(height: 10),

                            // ── App Name ─────────────────────────────────
                            _fadeRise(
                              context: context,
                              animation: _titleFade,
                              offsetY: 10,
                              child: Semantics(
                                header: true,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    'Nanay Anita',
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    style: TextStyle(
                                      fontFamily: 'PlayfairDisplay',
                                      fontFamilyFallback: _serifFallback,
                                      fontSize: titleSize,
                                      fontWeight: FontWeight.w700,
                                      height: 1.08,
                                      letterSpacing: -0.4,
                                      color: AppColors.warmDark,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 6),

                            // ── Full Name ────────────────────────────────
                            _fadeRise(
                              context: context,
                              animation: _nameFade,
                              offsetY: 8,
                              child: Text(
                                model.name,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: nameSize,
                                  fontWeight: FontWeight.w400,
                                  height: 1.25,
                                  letterSpacing: 0.1,
                                  color: AppColors.warmDark,
                                ),
                              ),
                            ),

                            const SizedBox(height: 14),

                            // ── Soft Years Pill (1940 ♥ 2025) ────────────
                            _fadeRise(
                              context: context,
                              animation: _yearsFade,
                              offsetY: 8,
                              child: Semantics(
                                label: lang.t('hero_years_label', {
                                  'birth': '${model.birthYear}',
                                  'passing': '${model.passingYear}',
                                }),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.paper,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: AppColors.sage.withValues(
                                        alpha: 0.36,
                                      ),
                                      width: 1.0,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '${model.birthYear}',
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: isDesktop ? 14.5 : 13.5,
                                          fontWeight: FontWeight.w500,
                                          letterSpacing: 0.4,
                                          color: AppColors.warmDark,
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                        ),
                                        child: Icon(
                                          Icons.favorite_rounded,
                                          size: 12,
                                          color: AppColors.sage.withValues(
                                            alpha: 0.65,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        '${model.passingYear}',
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: isDesktop ? 14.5 : 13.5,
                                          fontWeight: FontWeight.w500,
                                          letterSpacing: 0.4,
                                          color: AppColors.warmDark,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 24),

                            // ── Loading Label + Synced Progress Bar ──────
                            _fadeRise(
                              context: context,
                              animation: _loaderFade,
                              offsetY: 6,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text(
                                    'Loading...',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w400,
                                      letterSpacing: 0.1,
                                      color: AppColors.warmDark,
                                    ),
                                  ),
                                  const SizedBox(height: 9),
                                  SizedBox(
                                    width: barWidth,
                                    height: 3.5,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(999),
                                      child: AnimatedBuilder(
                                        animation: _progressFill,
                                        builder: (context, _) {
                                          return LinearProgressIndicator(
                                            value: _progressFill.value,
                                            backgroundColor: AppColors
                                                .warmBorder
                                                .withValues(alpha: 0.42),
                                            valueColor:
                                                const AlwaysStoppedAnimation<
                                                  Color
                                                >(AppColors.sage),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                ],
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
      ],
    );
  }
}

/// Circular botanical memorial crest for the splash screen:
/// curved `• SA MAHAL NA ALAALA •` header arc, double thin olive & champagne
/// rings, delicate white lily on the left, olive branch on the right, and an
/// interlocking calligraphic `NA` monogram in the center.
class _SplashBotanicalCrest extends StatefulWidget {
  const _SplashBotanicalCrest({
    required this.size,
    required this.arcText,
  });

  final double size;
  final String arcText;

  @override
  State<_SplashBotanicalCrest> createState() => _SplashBotanicalCrestState();
}

class _SplashBotanicalCrestState extends State<_SplashBotanicalCrest> {
  List<TextPainter>? _chars;
  double _totalWidth = 0;
  double _glyphHeight = 0;
  String? _cachedText;

  void _layoutArcText() {
    if (_chars != null && _cachedText == widget.arcText) return;
    if (_chars != null) {
      for (final tp in _chars!) {
        tp.dispose();
      }
    }

    const style = TextStyle(
      fontFamily: 'Inter',
      fontSize: 11.2,
      fontWeight: FontWeight.w500,
      letterSpacing: 1.4,
      color: AppColors.sage,
      height: 1.0,
    );

    final chars = <TextPainter>[];
    var totalWidth = 0.0;
    var maxH = 0.0;
    for (final rune in widget.arcText.runes) {
      final tp = TextPainter(
        text: TextSpan(text: String.fromCharCode(rune), style: style),
        textDirection: TextDirection.ltr,
      )..layout();
      chars.add(tp);
      totalWidth += tp.width;
      if (tp.height > maxH) maxH = tp.height;
    }

    _chars = chars;
    _totalWidth = totalWidth;
    _glyphHeight = maxH;
    _cachedText = widget.arcText;
  }

  @override
  void dispose() {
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
    _layoutArcText();
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: FittedBox(
        fit: BoxFit.contain,
        child: CustomPaint(
          size: const Size(240, 240),
          painter: _SplashCrestPainter(
            chars: _chars!,
            totalWidth: _totalWidth,
            glyphHeight: _glyphHeight,
          ),
        ),
      ),
    );
  }
}

class _SplashCrestPainter extends CustomPainter {
  const _SplashCrestPainter({
    required this.chars,
    required this.totalWidth,
    required this.glyphHeight,
  });

  final List<TextPainter> chars;
  final double totalWidth;
  final double glyphHeight;

  static const _olive = Color(0xFF4F5E49);
  static const _oliveLight = Color(0xFF8A9477);
  static const _berryFill = Color(0xFFA9A685);
  static const _champagne = Color(0xFFC4B89B);

  @override
  void paint(Canvas canvas, Size size) {
    const cx = 120.0;
    const cy = 132.0;

    _drawCurvedArcText(canvas, cx, cy);
    _drawWreathRings(canvas, cx, cy);
    _drawLeftLily(canvas);
    _drawRightOliveBranch(canvas);
    _drawMonogramNA(canvas);
  }

  void _drawCurvedArcText(Canvas canvas, double cx, double cy) {
    const arcRadius = 96.0;
    const dotGap = 10.0;
    const dotRadius = 2.1;

    final dotAngle = totalWidth / arcRadius / 2 + dotGap / arcRadius;
    final dotPaint = Paint()..color = _olive;

    for (final sign in const [-1.0, 1.0]) {
      canvas.drawCircle(
        Offset(
          cx + arcRadius * math.sin(sign * dotAngle),
          cy - arcRadius * math.cos(dotAngle),
        ),
        dotRadius,
        dotPaint,
      );
    }

    var offset = -totalWidth / 2;
    for (final tp in chars) {
      final w = tp.width;
      final angle = (offset + w / 2) / arcRadius;
      final x = cx + arcRadius * math.sin(angle);
      final y = cy - arcRadius * math.cos(angle);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(angle);
      tp.paint(canvas, Offset(-w / 2, -glyphHeight / 2));
      canvas.restore();
      offset += w;
    }
  }

  void _drawWreathRings(Canvas canvas, double cx, double cy) {
    final outerRect = Rect.fromCircle(center: Offset(cx, cy), radius: 74);
    final innerRect = Rect.fromCircle(center: Offset(cx, cy), radius: 68.5);

    final outerPaint = Paint()
      ..color = _olive.withValues(alpha: 0.88)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..strokeCap = StrokeCap.round;

    final innerPaint = Paint()
      ..color = _champagne.withValues(alpha: 0.90)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.round;

    // Upper arc between the lily and the olive branch.
    canvas.drawArc(outerRect, -2.30, 1.18, false, outerPaint);
    canvas.drawArc(innerRect, -2.26, 1.12, false, innerPaint);

    // Lower-right sweeping down to lower-left arc.
    canvas.drawArc(outerRect, -0.18, 2.54, false, outerPaint);
    canvas.drawArc(innerRect, -0.14, 2.46, false, innerPaint);
  }

  void _drawLeftLily(Canvas canvas) {
    final stroke = Paint()
      ..color = _olive
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.05
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final leafFill = Paint()
      ..color = _oliveLight.withValues(alpha: 0.16)
      ..style = PaintingStyle.fill;

    final petalFill = Paint()
      ..color = AppColors.paper
      ..style = PaintingStyle.fill;

    // Main curved stem following the lower-left circle edge.
    final stem = Path()
      ..moveTo(74, 188)
      ..cubicTo(60, 174, 52, 152, 54, 122);
    canvas.drawPath(stem, stroke);

    // Slender foliage leaves branching from the stem.
    void drawLeaf(
      Offset base,
      Offset tip,
      Offset ctrl1,
      Offset ctrl2,
    ) {
      final path = Path()
        ..moveTo(base.dx, base.dy)
        ..quadraticBezierTo(ctrl1.dx, ctrl1.dy, tip.dx, tip.dy)
        ..quadraticBezierTo(ctrl2.dx, ctrl2.dy, base.dx, base.dy)
        ..close();
      canvas.drawPath(path, leafFill);
      canvas.drawPath(path, stroke);
    }

    // Outer lower leaf
    drawLeaf(
      const Offset(66, 178),
      const Offset(34, 158),
      const Offset(47, 174),
      const Offset(54, 161),
    );
    // Outer mid leaf
    drawLeaf(
      const Offset(58, 162),
      const Offset(32, 140),
      const Offset(42, 156),
      const Offset(48, 144),
    );
    // Inner leaf curving up-right
    drawLeaf(
      const Offset(65, 176),
      const Offset(68, 144),
      const Offset(61, 160),
      const Offset(72, 158),
    );
    // Upper inner leaf near lily base
    drawLeaf(
      const Offset(56, 150),
      const Offset(66, 128),
      const Offset(56, 138),
      const Offset(66, 140),
    );

    // Closed lily bud branching left from the stem.
    final budStem = Path()
      ..moveTo(54, 146)
      ..quadraticBezierTo(46, 141, 42, 135);
    canvas.drawPath(budStem, stroke);

    final bud = Path()
      ..moveTo(43, 136)
      ..cubicTo(35, 133, 29, 125, 31, 118)
      ..cubicTo(38, 121, 44, 128, 43, 136)
      ..close();
    canvas.drawPath(bud, petalFill);
    canvas.drawPath(bud, stroke);

    // Open 6-petal white lily centered at (57, 108).
    const center = Offset(57, 108);
    void drawPetal(double angleDeg, double length, double width) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angleDeg * math.pi / 180);
      final p = Path()
        ..moveTo(0, 0)
        ..cubicTo(
          width * 0.45,
          -length * 0.30,
          width * 0.48,
          -length * 0.72,
          0,
          -length,
        )
        ..cubicTo(
          -width * 0.48,
          -length * 0.72,
          -width * 0.45,
          -length * 0.30,
          0,
          0,
        )
        ..close();
      canvas.drawPath(p, petalFill);
      canvas.drawPath(p, stroke);

      // Subtle center vein
      canvas.drawLine(
        const Offset(0, -3),
        Offset(0, -length * 0.62),
        Paint()
          ..color = _olive.withValues(alpha: 0.45)
          ..strokeWidth = 0.7
          ..strokeCap = StrokeCap.round,
      );
      canvas.restore();
    }

    // Back petals first
    drawPetal(-58, 22, 13);
    drawPetal(54, 21, 13);
    drawPetal(175, 20, 12);
    // Front petals
    drawPetal(-4, 24, 14);
    drawPetal(-118, 22, 13);
    drawPetal(116, 22, 13);

    // Delicate stamens in the center
    final stamenPaint = Paint()
      ..color = _olive
      ..strokeWidth = 0.8
      ..strokeCap = StrokeCap.round;
    final antherPaint = Paint()..color = _berryFill;
    for (final tip in const [
      Offset(-4, -9),
      Offset(2, -10),
      Offset(6, -5),
    ]) {
      canvas.drawLine(center, center + tip, stamenPaint);
      canvas.drawCircle(center + tip, 1.35, antherPaint);
    }
  }

  void _drawRightOliveBranch(Canvas canvas) {
    final stroke = Paint()
      ..color = _olive
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.05
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final leafFill = Paint()
      ..color = _oliveLight.withValues(alpha: 0.18)
      ..style = PaintingStyle.fill;

    final berryFill = Paint()
      ..color = _berryFill
      ..style = PaintingStyle.fill;

    // Graceful upper-right stem hugging the outer circle.
    final stem = Path()
      ..moveTo(194, 124)
      ..cubicTo(192, 98, 178, 76, 152, 64);
    canvas.drawPath(stem, stroke);

    void drawOliveLeaf(Offset base, double angleDeg, double len, double w) {
      canvas.save();
      canvas.translate(base.dx, base.dy);
      canvas.rotate(angleDeg * math.pi / 180);
      final p = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(w, -len * 0.48, 0, -len)
        ..quadraticBezierTo(-w, -len * 0.48, 0, 0)
        ..close();
      canvas.drawPath(p, leafFill);
      canvas.drawPath(p, stroke);
      canvas.drawLine(
        Offset.zero,
        Offset(0, -len * 0.65),
        Paint()
          ..color = _olive.withValues(alpha: 0.45)
          ..strokeWidth = 0.7,
      );
      canvas.restore();
    }

    // Paired olive leaves along the branch
    drawOliveLeaf(const Offset(193, 114), 10, 21, 5.2);
    drawOliveLeaf(const Offset(190, 112), -36, 18, 4.8);

    drawOliveLeaf(const Offset(185, 96), -6, 20, 5.0);
    drawOliveLeaf(const Offset(180, 92), -68, 17, 4.6);

    drawOliveLeaf(const Offset(170, 77), -34, 20, 5.0);
    drawOliveLeaf(const Offset(166, 76), -94, 16, 4.5);

    // Terminal leaf at tip
    drawOliveLeaf(const Offset(154, 65), -62, 18, 4.8);

    // Two small olive berries tucked along the inner side of the branch
    void drawBerry(Offset pos, double angleDeg) {
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(angleDeg * math.pi / 180);
      final rect = Rect.fromCenter(center: Offset.zero, width: 6.4, height: 8.6);
      canvas.drawOval(rect, berryFill);
      canvas.drawOval(rect, stroke);
      canvas.restore();
    }

    drawBerry(const Offset(176, 98), -22);
    drawBerry(const Offset(170, 72), -48);
  }

  void _drawMonogramNA(Canvas canvas) {
    final fill = Paint()
      ..color = _olive
      ..style = PaintingStyle.fill;

    final thinStroke = Paint()
      ..color = _olive
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // ── Calligraphic N (upper-left) ──────────────────────────────────
    // Top-left serif cap
    canvas.drawLine(
      const Offset(88, 102),
      const Offset(99, 102),
      Paint()
        ..color = _olive
        ..strokeWidth = 1.9
        ..strokeCap = StrokeCap.round,
    );

    // Left vertical stem curving gracefully into a bottom-left flourish
    final nLeftStem = Path()
      ..moveTo(95, 102)
      ..lineTo(95, 134)
      ..cubicTo(95, 148, 88, 152, 81, 148);
    canvas.drawPath(nLeftStem, thinStroke);

    // Thick calligraphic diagonal of N
    final nDiagonal = Path()
      ..moveTo(94, 102)
      ..lineTo(100.5, 102)
      ..lineTo(125.5, 139)
      ..lineTo(123.5, 144)
      ..lineTo(95, 106)
      ..close();
    canvas.drawPath(nDiagonal, fill);

    // Right vertical stem rising smoothly into an arching top swash over A
    final nRightSwash = Path()
      ..moveTo(124.5, 142)
      ..lineTo(124.5, 112)
      ..cubicTo(124.5, 95, 136, 90, 145, 96);
    canvas.drawPath(
      nRightSwash,
      Paint()
        ..color = _olive
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.1
        ..strokeCap = StrokeCap.round,
    );

    // ── Calligraphic A (lower-right, interlocking) ───────────────────
    // Left slender leg sweeping down into a soft calligraphic curl
    final aLeftLeg = Path()
      ..moveTo(138.5, 115)
      ..lineTo(122, 154)
      ..cubicTo(118, 163, 109, 166, 104, 162)
      ..cubicTo(100, 159, 101, 154, 105, 153);
    canvas.drawPath(aLeftLeg, thinStroke);

    // Thick right leg of A (tapered calligraphic wedge)
    final aRightLeg = Path()
      ..moveTo(137.5, 115)
      ..lineTo(141.5, 115)
      ..lineTo(157.5, 158)
      ..lineTo(151.0, 158)
      ..close();
    canvas.drawPath(aRightLeg, fill);

    // Crisp horizontal serif foot on A's right leg
    canvas.drawLine(
      const Offset(147, 158),
      const Offset(161, 158),
      Paint()
        ..color = _olive
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round,
    );

    // Graceful sweeping crossbar connecting across A's legs
    final aCrossbar = Path()
      ..moveTo(106, 149)
      ..cubicTo(118, 145, 132, 145, 148, 145.5);
    canvas.drawPath(
      aCrossbar,
      Paint()
        ..color = _olive
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.9
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _SplashCrestPainter oldDelegate) {
    return oldDelegate.chars.length != chars.length ||
        oldDelegate.totalWidth != totalWidth;
  }
}
