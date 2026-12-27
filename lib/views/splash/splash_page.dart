import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nita/core/constants/app_constants.dart';
import 'package:nita/core/constants/app_routes.dart';
import 'package:nita/core/localization/language_provider.dart';
import 'package:nita/core/utils/guide_art_precache.dart';
import 'package:nita/core/utils/motion.dart';
import 'package:nita/core/utils/navigation.dart';
import 'package:nita/controllers/guide_controller.dart';
import 'package:nita/models/home_model.dart';
import 'package:nita/views/home/home_page.dart';
import 'package:nita/views/splash/entry_page.dart';
import 'package:nita/controllers/home_controller.dart';
import 'package:nita/data/visitors/visitor_repository.dart';
import 'package:nita/widgets/app_brand_bar.dart';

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
  static const _alwaysAskInDebugForTesting = false;
  final VisitorRepository _visitorRepo = const VisitorRepository();
  bool _hasVisitor = false;

  @override
  void initState() {
    super.initState();
    _autoAdvance();

    // Warm the guide artwork while the visitor is still on the splash, so the
    // choice dialog and the guide can paint the mascot on their first frame
    // instead of showing an empty slot while the PNG decodes.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      precacheGuideArt(context);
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
    // Testing: debug builds always ask, release keeps remember-me.
    if (kDebugMode && _alwaysAskInDebugForTesting) {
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

    Navigator.of(context).pushReplacement(fadeRoute(target));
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
      body: Column(
        children: [
          // Splash header: brand + language only. No settings gear and no
          // visitor greeting here — greeting lives on the homepage header.
          const AppBrandBar(),
          Expanded(
            child: Semantics(
              label: lang.t('app_title'),
              child: const SafeArea(
                top: false,
                child: _SplashArchedHero(model: grandmother),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Editorial arched-niche memorial splash on warm parchment: double-rimmed
/// champagne arch framing Nanay Anita's transparent cutout, symmetrical white
/// lilies & olive sprigs flanking the lower arch, sage `SA MAHAL ♥ NA ALAALA`
/// pill, 2-line PlayfairDisplay name, outlined years pill, and italic tagline.
///
/// Opens with a gentle staggered entrance followed by subtle living motion
/// (breathing arch glow, soft botanical sway, and drifting warm light motes).
/// Respects OS reduced-motion via [animationsDisabled].
class _SplashArchedHero extends StatefulWidget {
  const _SplashArchedHero({required this.model});

  final HomeModel model;

  @override
  State<_SplashArchedHero> createState() => _SplashArchedHeroState();
}

class _SplashArchedHeroState extends State<_SplashArchedHero>
    with TickerProviderStateMixin {
  static const _serifFallback = ['Times New Roman', 'serif'];

  late final AnimationController _entrance;
  late final AnimationController _ambient;

  late final Animation<double> _archFade;
  late final Animation<double> _archScale;
  late final Animation<double> _liliesFade;
  late final Animation<double> _liliesScale;
  late final Animation<double> _pillFade;
  late final Animation<double> _nameFade;
  late final Animation<double> _yearsFade;
  late final Animation<double> _taglineFade;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1450),
    );
    _ambient = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4600),
    );

    _archFade = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOutCubic),
    );
    _archScale = Tween<double>(begin: 0.95, end: 1.0).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(0.0, 0.50, curve: Curves.easeOutCubic),
      ),
    );
    _liliesFade = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.16, 0.58, curve: Curves.easeOutCubic),
    );
    _liliesScale = Tween<double>(begin: 0.90, end: 1.0).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(0.16, 0.62, curve: Curves.easeOutCubic),
      ),
    );
    _pillFade = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.30, 0.66, curve: Curves.easeOutCubic),
    );
    _nameFade = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.42, 0.78, curve: Curves.easeOutCubic),
    );
    _yearsFade = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.56, 0.88, curve: Curves.easeOutCubic),
    );
    _taglineFade = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.68, 1.00, curve: Curves.easeOutCubic),
    );

    if (animationsDisabled()) {
      _entrance.value = 1.0;
    } else {
      _entrance.forward();
      _ambient.repeat();
    }
  }

  @override
  void dispose() {
    _entrance.dispose();
    _ambient.dispose();
    super.dispose();
  }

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
    final modelName = widget.model.name;
    if (modelName.trim().toLowerCase() == 'anita daiz lumbao') {
      return (line1: 'Anita', line2: 'Daiz Lumbao');
    }
    final parts = modelName.trim().split(RegExp(r'\s+'));
    if (parts.length <= 2) {
      return (line1: modelName, line2: '');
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

  Widget _fadeRise({
    required Animation<double> progress,
    required Widget child,
    double offsetY = 12,
  }) {
    return AnimatedBuilder(
      animation: progress,
      builder: (context, child) {
        final t = progress.value;
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, (1.0 - t) * offsetY),
            child: child,
          ),
        );
      },
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final model = widget.model;
    final header = _splitHeader(lang);
    final name = _splitName();
    final tagline = _formattedTagline(lang.t('hero_tagline'));

    return LayoutBuilder(
      builder: (context, constraints) {
        return ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Static warm parchment + layered waves.
              CustomPaint(
                size: Size(constraints.maxWidth, constraints.maxHeight),
                painter: const MemorialParchmentBackdropPainter(),
              ),

              // Subtle drifting warm golden motes.
              Positioned.fill(
                child: ExcludeSemantics(
                  child: RepaintBoundary(
                    child: AnimatedBuilder(
                      animation: _ambient,
                      builder: (context, _) => CustomPaint(
                        painter: _SplashFloatingMotesPainter(
                          phase: _ambient.value,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              Align(
                alignment: const Alignment(0, -0.06),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 42,
                    vertical: 28,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: math.min(constraints.maxWidth * 0.72, 276),
                      maxHeight: constraints.maxHeight * 0.70,
                    ),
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
                            // ── Arched portrait niche + flanking white lilies ──
                            Semantics(
                              label: lang.t('hero_portrait_label', {
                                'name': model.name,
                              }),
                              image: true,
                              child: _SplashArchedPortraitWithLilies(
                                archFade: _archFade,
                                archScale: _archScale,
                                liliesFade: _liliesFade,
                                liliesScale: _liliesScale,
                                ambient: _ambient,
                              ),
                            ),

                            const SizedBox(height: 6),

                            // ── ── [ SA MAHAL ♥ NA ALAALA ] ── ──────────────
                            AnimatedBuilder(
                              animation: _pillFade,
                              builder: (context, child) {
                                final t = _pillFade.value;
                                return Opacity(
                                  opacity: t,
                                  child: Transform.translate(
                                    offset: Offset(0, (1.0 - t) * 10),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          width: 42 * t,
                                          height: 0.9,
                                          color: AppColors.warmBorder,
                                        ),
                                        const SizedBox(width: 8),
                                        child!,
                                        const SizedBox(width: 8),
                                        Container(
                                          width: 42 * t,
                                          height: 0.9,
                                          color: AppColors.warmBorder,
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.sage,
                                  borderRadius: BorderRadius.circular(999),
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
                            ),

                            const SizedBox(height: 10),

                            // ── 2-line serif name ───────────────────────────
                            _fadeRise(
                              progress: _nameFade,
                              offsetY: 12,
                              child: Semantics(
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
                            ),

                            const SizedBox(height: 14),

                            // ── Outlined years pill (1940 – 2025) ──────────
                            _fadeRise(
                              progress: _yearsFade,
                              offsetY: 10,
                              child: Semantics(
                                label: lang.t('hero_years_label', {
                                  'birth': '${model.birthYear}',
                                  'passing': '${model.passingYear}',
                                }),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 28,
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
                                  child: Text(
                                    '${model.birthYear}  \u2013  ${model.passingYear}',
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 16.5,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 1.3,
                                      color: AppColors.warmDark,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 14),

                            // ── Italic serif tagline quote ──────────────────
                            _fadeRise(
                              progress: _taglineFade,
                              offsetY: 8,
                              child: Padding(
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
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SplashArchedPortraitWithLilies extends StatelessWidget {
  const _SplashArchedPortraitWithLilies({
    required this.archFade,
    required this.archScale,
    required this.liliesFade,
    required this.liliesScale,
    required this.ambient,
  });

  final Animation<double> archFade;
  final Animation<double> archScale;
  final Animation<double> liliesFade;
  final Animation<double> liliesScale;
  final Animation<double> ambient;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 294,
      height: 194,
      child: FittedBox(
        fit: BoxFit.contain,
        child: SizedBox(
          width: 376,
          height: 248,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
          // 1. Double-rimmed champagne arch with softly breathing warm glow.
          Positioned(
            top: 4,
            child: AnimatedBuilder(
              animation: Listenable.merge([archFade, archScale, ambient]),
              builder: (context, _) {
                final breath =
                    0.5 + 0.5 * math.sin(ambient.value * math.pi * 2);
                return Opacity(
                  opacity: archFade.value,
                  child: Transform.scale(
                    scale: archScale.value,
                    alignment: Alignment.bottomCenter,
                    child: CustomPaint(
                      size: const Size(224, 224),
                      painter: _SplashArchNichePainter(glowIntensity: breath),
                    ),
                  ),
                );
              },
            ),
          ),

          // 2. Nanay Anita's transparent cutout gently rising into the arch.
          Positioned(
            top: 14,
            child: AnimatedBuilder(
              animation: Listenable.merge([archFade, archScale]),
              builder: (context, child) {
                final t = archFade.value;
                return Opacity(
                  opacity: t,
                  child: Transform.translate(
                    offset: Offset(0, (1.0 - t) * 10),
                    child: Transform.scale(
                      scale: archScale.value,
                      alignment: Alignment.bottomCenter,
                      child: child,
                    ),
                  ),
                );
              },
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
          ),

          // 3. Symmetrical white lilies blooming in + subtle living breeze sway.
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: Listenable.merge([liliesFade, liliesScale, ambient]),
                builder: (context, child) {
                  final sway =
                      math.sin(ambient.value * math.pi * 2) * 0.012;
                  return Opacity(
                    opacity: liliesFade.value,
                    child: Transform.scale(
                      scale: liliesScale.value,
                      alignment: const Alignment(0, 0.65),
                      child: Transform.rotate(
                        angle: sway,
                        alignment: const Alignment(0, 0.78),
                        child: child,
                      ),
                    ),
                  );
                },
                child: const CustomPaint(
                  painter: SymmetricalArchLiliesPainter(),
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

class _SplashArchNichePainter extends CustomPainter {
  const _SplashArchNichePainter({required this.glowIntensity});

  final double glowIntensity;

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

    final glowAlpha = 0.58 + 0.28 * glowIntensity;
    final glowRadius = size.width * (0.42 + 0.06 * glowIntensity);

    canvas.save();
    canvas.clipPath(innerPath);
    canvas.drawCircle(
      Offset(size.width / 2, size.height * 0.44),
      glowRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.paper.withValues(alpha: glowAlpha),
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

    canvas.drawPath(
      _archPath(innerRect),
      Paint()
        ..color = AppColors.paper
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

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
  bool shouldRepaint(covariant _SplashArchNichePainter oldDelegate) =>
      oldDelegate.glowIntensity != glowIntensity;
}

/// Whisper-subtle warm golden motes drifting gently upward across the
/// parchment splash backdrop.
class _SplashFloatingMotesPainter extends CustomPainter {
  const _SplashFloatingMotesPainter({required this.phase});

  final double phase;

  static const _moteCount = 12;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < _moteCount; i++) {
      final seedX = (i * 0.61803398875) % 1.0;
      final seedY = (i * 0.38196601125) % 1.0;
      final speed = 0.25 + (i % 3) * 0.12;
      final yFrac = (seedY - phase * speed) % 1.0;
      final xDrift = math.sin((phase + i * 0.21) * math.pi * 2) * 10.0;
      final x = seedX * size.width + xDrift;
      final y = (yFrac < 0 ? yFrac + 1.0 : yFrac) * size.height;

      // Softly fade near top and bottom edges so motes never pop in/out.
      final edgeFade = math.sin(
        ((yFrac < 0 ? yFrac + 1.0 : yFrac).clamp(0.0, 1.0)) * math.pi,
      );
      final alpha = (0.14 + (i % 4) * 0.04) * edgeFade;
      final radius = 1.8 + (i % 3) * 1.1;

      paint.color = (i.isEven ? AppColors.gold : AppColors.medallionGoldLight)
          .withValues(alpha: alpha);
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SplashFloatingMotesPainter oldDelegate) =>
      oldDelegate.phase != phase;
}
