import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nita/core/constants/app_constants.dart';
import 'package:nita/core/constants/app_routes.dart';
import 'package:nita/core/localization/language_provider.dart';
import 'package:nita/core/ui/responsive.dart';
import 'package:nita/core/utils/guide_art_precache.dart';
import 'package:nita/controllers/guide_controller.dart';
import 'package:nita/views/home/home_page.dart';
import 'package:nita/views/splash/entry_page.dart';
import 'package:nita/controllers/home_controller.dart';
import 'package:nita/data/visitors/visitor_repository.dart';
import 'package:nita/widgets/app_brand_bar.dart';
import 'package:nita/widgets/curved_memorial_header.dart';
import 'package:nita/widgets/framed_memorial_portrait.dart';
import 'package:nita/widgets/ornament_divider.dart';
import 'package:nita/widgets/pulsing_diamond.dart';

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
  static const _portraitSize = 104.0;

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

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        pageBuilder: (context, animation, secondaryAnimation) => target,
      ),
    );
  }

  /// Static night-vigil background behind the splash.
  Widget _ambience() {
    return const Positioned.fill(
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _NightVigilBackgroundPainter(),
            size: Size.infinite,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    // The form is a second step: it only appears after the splash advances
    // (and only once the local remember-me check has resolved). Returning
    // devices go straight to home instead (see _proceed).
    const grandmother = HomeController.grandmother;

    return Scaffold(
      backgroundColor: AppColors.warmDark,
      body: Column(
        children: [
          // Splash header: brand + language only. No settings gear and no
          // visitor greeting here — greeting lives on the homepage header.
          const AppBrandBar(),
          Expanded(
            child: Semantics(
              label: lang.t('app_title'),
              child: Stack(
                children: [
                  _ambience(),
                  Positioned.fill(
                    child: SafeArea(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: _SplashContent(
                              portraitSize: Responsive.isDesktop(context)
                                  ? 132.0
                                  : _portraitSize,
                              isDesktop: Responsive.isDesktop(context),
                              lovingMemory: lang.t(
                                'tribute_in_loving_memory',
                              ),
                              name: grandmother.name,
                              years:
                                  '${grandmother.birthYear}  •  ${grandmother.passingYear}',
                              quote: lang.t('splash_quote'),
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
        ],
      ),
    );
  }
}

class _SplashContent extends StatelessWidget {
  const _SplashContent({
    required this.portraitSize,
    required this.isDesktop,
    required this.lovingMemory,
    required this.name,
    required this.years,
    required this.quote,
  });

  final double portraitSize;
  final bool isDesktop;
  final String lovingMemory;
  final String name;
  final String years;
  final String quote;

  // Playfair Display is the display voice; the serif fallback keeps the
  // words visible on platforms without the bundled face.
  static const _serifFallback = ['Times New Roman', 'serif'];

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Arched "In Loving Memory" riding the top of the framed portrait.
        CurvedMemorialHeader(text: lovingMemory),
        const SizedBox(height: 12),
        FramedMemorialPortrait(size: portraitSize),
        SizedBox(height: isDesktop ? 30 : 26),
        Text(
          name,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'PlayfairDisplay',
            fontFamilyFallback: _serifFallback,
            fontSize: isDesktop ? 38 : 30,
            fontWeight: FontWeight.w600,
            color: AppColors.cream,
            height: 1.1,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          years,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: isDesktop ? 15 : 14,
            color: AppColors.goldLight,
            letterSpacing: 3,
            fontWeight: FontWeight.w300,
          ),
        ),
        const SizedBox(height: 20),
        OrnamentDivider(lineLength: isDesktop ? 140 : 96, lineAlpha: 0.4),
        const SizedBox(height: 20),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: isDesktop ? 460 : 300),
          child: Text(
            quote,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'PlayfairDisplay',
              fontFamilyFallback: _serifFallback,
              fontStyle: FontStyle.italic,
              fontSize: isDesktop ? 17 : 15,
              color: AppColors.petalBlush,
              height: 1.6,
            ),
          ),
        ),
        const SizedBox(height: 40),
        const Opacity(opacity: 0.85, child: PulsingDiamond()),
      ],
    );
  }
}

/// Static night-vigil backdrop: a soft gold glow behind the portrait, subtle
/// gold diamonds, and a quiet ground mist.
class _NightVigilBackgroundPainter extends CustomPainter {
  const _NightVigilBackgroundPainter();

  static const _diamondCount = 16;

  @override
  void paint(Canvas canvas, Size size) {
    final minSide = math.min(size.width, size.height);

    // Soft gold warmth behind the portrait — the candle glow of the vigil.
    final glowCenter = Offset(size.width * 0.5, size.height * 0.34);
    final glowRadius = minSide * 0.62;
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.paleGold.withValues(alpha: 0.10),
          AppColors.paleGold.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromCircle(center: glowCenter, radius: glowRadius));
    canvas.drawCircle(glowCenter, glowRadius, glowPaint);

    // Static gold diamonds scattered subtly across the vigil backdrop.
    final diamondPaint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < _diamondCount; i++) {
      final x = ((i * 0.61803398875) % 1.0) * size.width;
      final y = ((i * 0.3571) % 1.0) * size.height;
      final side = 3.0 + (i % 3) * 1.5;
      final alpha = 0.05 + (i % 5) * 0.02;
      diamondPaint.color = AppColors.gold.withValues(alpha: alpha);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(math.pi / 4);
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: side, height: side),
        diamondPaint,
      );
      canvas.restore();
    }

    // Soft ground mist along the bottom.
    diamondPaint.color = AppColors.petalBlush.withValues(alpha: 0.05);
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 1.02),
      minSide * 0.55,
      diamondPaint,
    );
    diamondPaint.color = AppColors.rose.withValues(alpha: 0.05);
    canvas.drawCircle(
      Offset(size.width * 0.15, size.height * 1.0),
      minSide * 0.35,
      diamondPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _NightVigilBackgroundPainter oldDelegate) =>
      false;
}
