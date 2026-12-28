import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nita/core/constants/app_constants.dart';
import 'package:nita/core/constants/app_routes.dart';
import 'package:nita/core/localization/language_provider.dart';
import 'package:nita/core/ui/responsive.dart';
import 'package:nita/core/utils/guide_art_precache.dart';
import 'package:nita/core/utils/motion.dart';
import 'package:nita/core/utils/navigation.dart';
import 'package:nita/controllers/guide_controller.dart';
import 'package:nita/controllers/home_controller.dart';
import 'package:nita/models/home_model.dart';
import 'package:nita/views/home/home_page.dart';
import 'package:nita/views/splash/entry_page.dart';
import 'package:nita/data/visitors/visitor_repository.dart';
import 'package:nita/widgets/language_toggle.dart';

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
/// top-right language switcher, centered "Nanay Anita" serif wordmark, full
/// name, soft `1940 — 2025` pill, italic memorial quote, and a bottom progress
/// bar synced to the splash screen's [_autoAdvanceDelay] duration.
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
  late final Animation<double> _titleFade;
  late final Animation<double> _nameFade;
  late final Animation<double> _yearsFade;
  late final Animation<double> _quoteFade;
  late final Animation<double> _loaderFade;
  late final Animation<double> _progressFill;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    _titleFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.00, 0.24, curve: Curves.easeOutCubic),
    );
    _nameFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.08, 0.32, curve: Curves.easeOutCubic),
    );
    _yearsFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.16, 0.40, curve: Curves.easeOutCubic),
    );
    _quoteFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.24, 0.48, curve: Curves.easeOutCubic),
    );
    _loaderFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.12, 0.34, curve: Curves.easeOutCubic),
    );
    _progressFill = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.04, 0.98, curve: Curves.easeInOutCubic),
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

  String _firstQuoteLine(String raw) {
    final first = raw
        .split('\n')
        .map((s) => s.trim())
        .firstWhere((s) => s.isNotEmpty, orElse: () => '');
    if (first.isEmpty) return '';
    var cleaned = first;
    if (cleaned.endsWith(',')) {
      cleaned = '${cleaned.substring(0, cleaned.length - 1)}.';
    } else if (!cleaned.endsWith('.') &&
        !cleaned.endsWith('!') &&
        !cleaned.endsWith('?')) {
      cleaned = '$cleaned.';
    }
    return '\u201C$cleaned\u201D';
  }

  Widget _fadeRise({
    required Animation<double> animation,
    required Widget child,
    double offsetY = 10,
  }) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final t = animation.value;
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
    final isDesktop = Responsive.isDesktop(context);
    final isTablet = Responsive.isTablet(context);
    final model = widget.model;
    final quote = _firstQuoteLine(lang.t('splash_quote'));

    final loadingLabel = lang.isEnglish
        ? 'Preparing the memories...'
        : (lang.isBicol
              ? 'Inaandam an mga pagromdom...'
              : 'Inihahanda ang mga alaala...');
    final footerLabel = lang.isEnglish
        ? 'The lineage of the Lumbao Family'
        : (lang.isBicol
              ? 'An lahi kan Pamilyang Lumbao'
              : 'Ang lahi ng Pamilyang Lumbao');

    final titleSize = isDesktop ? 58.0 : (isTablet ? 52.0 : 44.0);
    final nameSize = isDesktop ? 19.0 : 17.0;
    final quoteSize = isDesktop ? 18.0 : 16.5;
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

        // Main vertical layout: centered typographic block + bottom loader.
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

              // Centered memorial typography.
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: MediaQuery.withClampedTextScaling(
                        maxScaleFactor: 1.15,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // ── App Name ─────────────────────────────────
                            _fadeRise(
                              animation: _titleFade,
                              offsetY: 12,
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

                            const SizedBox(height: 8),

                            // ── Full Name ────────────────────────────────
                            _fadeRise(
                              animation: _nameFade,
                              offsetY: 8,
                              child: Text(
                                model.name,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: nameSize,
                                  fontWeight: FontWeight.w500,
                                  height: 1.25,
                                  letterSpacing: 0.1,
                                  color: AppColors.warmDark,
                                ),
                              ),
                            ),

                            const SizedBox(height: 16),

                            // ── Soft Years Pill (1940 — 2025) ────────────
                            _fadeRise(
                              animation: _yearsFade,
                              offsetY: 8,
                              child: Semantics(
                                label: lang.t('hero_years_label', {
                                  'birth': '${model.birthYear}',
                                  'passing': '${model.passingYear}',
                                }),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.warmBorder.withValues(
                                      alpha: 0.22,
                                    ),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: AppColors.border,
                                      width: 0.9,
                                    ),
                                  ),
                                  child: Text(
                                    '${model.birthYear} \u2014 ${model.passingYear}',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: isDesktop ? 14.5 : 13.5,
                                      fontWeight: FontWeight.w500,
                                      letterSpacing: 0.5,
                                      color: AppColors.warmMid,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            if (quote.isNotEmpty) ...[
                              const SizedBox(height: 28),
                              // ── Italic Memorial Quote ──────────────────
                              _fadeRise(
                                animation: _quoteFade,
                                offsetY: 8,
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 320,
                                  ),
                                  child: Text(
                                    quote,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily: 'PlayfairDisplay',
                                      fontFamilyFallback: _serifFallback,
                                      fontStyle: FontStyle.italic,
                                      fontSize: quoteSize,
                                      fontWeight: FontWeight.w400,
                                      height: 1.45,
                                      color: AppColors.warmMid,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Bottom synced progress bar + loading & lineage captions.
              Padding(
                padding: EdgeInsets.fromLTRB(
                  24,
                  0,
                  24,
                  isDesktop ? 32 : 24,
                ),
                child: _fadeRise(
                  animation: _loaderFade,
                  offsetY: 6,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: barWidth,
                        height: 2.5,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: AnimatedBuilder(
                            animation: _progressFill,
                            builder: (context, _) {
                              return LinearProgressIndicator(
                                value: _progressFill.value,
                                backgroundColor: AppColors.warmBorder
                                    .withValues(alpha: 0.42),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppColors.sage,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        loadingLabel,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12.5,
                          fontWeight: FontWeight.w400,
                          letterSpacing: 0.1,
                          color: AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        footerLabel,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12.5,
                          fontWeight: FontWeight.w400,
                          letterSpacing: 0.1,
                          color: AppColors.muted.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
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
