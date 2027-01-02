import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nanay_anita/core/constants/app_constants.dart';
import 'package:nanay_anita/core/constants/app_routes.dart';
import 'package:nanay_anita/core/localization/language_provider.dart';
import 'package:nanay_anita/core/ui/responsive.dart';
import 'package:nanay_anita/core/utils/app_warmup_cache.dart';
import 'package:nanay_anita/core/utils/motion.dart';
import 'package:nanay_anita/core/utils/navigation.dart';
import 'package:nanay_anita/controllers/guide_controller.dart';
import 'package:nanay_anita/controllers/home_controller.dart';
import 'package:nanay_anita/models/home_model.dart';
import 'package:nanay_anita/views/home/home_page.dart';
import 'package:nanay_anita/views/splash/entry_page.dart';
import 'package:nanay_anita/data/visitors/visitor_repository.dart';
import 'package:nanay_anita/widgets/language_toggle.dart';
import 'package:nanay_anita/widgets/memorial_crest.dart';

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
  Timer? _advanceTimer;

  /// Visitor gate state: required name + address, asked once per device.
  /// Returning visitors (saved locally) skip the form entirely.
  final VisitorRepository _visitorRepo = const VisitorRepository();
  bool _hasVisitor = false;

  @override
  void initState() {
    super.initState();
    _autoAdvance();
  }

  @override
  void dispose() {
    _advanceTimer?.cancel();
    super.dispose();
  }

  /// Runs the full splash animation while preloading and caching Home and the
  /// other tabs in the background (hero portrait, memory-card layout & photos,
  /// gallery manifest & audio list in an isolate, plus Family/Words portraits)
  /// so the app opens ready to render instantaneously once the splash completes.
  Future<void> _autoAdvance() async {
    final startedAt = DateTime.now();
    final visitorCheck = _checkVisitor();

    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;

    // Warm critical Home + Gallery caches in parallel with the splash screen.
    final criticalWarmup = AppWarmupCache.warmCritical(context);

    final hasVisitor = await visitorCheck;
    if (!mounted) return;

    final hasEntered =
        context.read<GuideController>().hasEnteredInfo || hasVisitor;

    // Continue warming the remaining tabs (Family, Words, Gallery thumbnails,
    // remaining Home memories, and Entry guide art) while the splash finishes.
    unawaited(
      AppWarmupCache.warmSecondary(context, isNewVisitor: !hasEntered),
    );

    final elapsed = DateTime.now().difference(startedAt);
    final remaining = _autoAdvanceDelay - elapsed;
    await Future.wait([
      criticalWarmup,
      _waitRemaining(remaining),
    ]);
    _proceed();
  }

  Future<void> _waitRemaining(Duration remaining) {
    if (remaining <= Duration.zero) return Future<void>.value();
    final completer = Completer<void>();
    _advanceTimer = Timer(remaining, () {
      if (!completer.isCompleted) completer.complete();
    });
    return completer.future;
  }

  /// Remember-me: returning devices go straight to home; new visitors get
  /// the form.
  Future<bool> _checkVisitor() async {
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
    if (!mounted) return false;
    _hasVisitor = hasVisitor;
    debugPrint('SplashGate: hasVisitor=$hasVisitor');
    return hasVisitor;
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

/// Editorial splash screen: warm parchment ground, floating top-right language
/// switcher, and the unchanged botanical memorial crest. The identity lockup
/// stacks on smaller screens and opens into a split composition on desktop.
///
/// Respects OS reduced-motion via [animationsDisabled].
class _SplashTitleHero extends StatefulWidget {
  const _SplashTitleHero({required this.model, required this.duration});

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
    _controller = AnimationController(vsync: this, duration: widget.duration);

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

    Widget buildCrest() => _fadeRise(
      context: context,
      animation: _crestFade,
      offsetY: 12,
      beginScale: 0.97,
      child: MemorialCrest(size: crestSize, arcText: arcTitle),
    );

    Widget buildIdentity({required bool centered}) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: centered
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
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
                textAlign: centered ? TextAlign.center : TextAlign.start,
                maxLines: 1,
                style: TextStyle(
                  fontFamily: 'PlayfairDisplay',
                  fontFamilyFallback: _serifFallback,
                  fontSize: titleSize,
                  fontWeight: FontWeight.w700,
                  height: 1.08,
                  letterSpacing: -0.5,
                  color: AppColors.warmDeep,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        _fadeRise(
          context: context,
          animation: _nameFade,
          offsetY: 8,
          child: Text(
            model.name,
            textAlign: centered ? TextAlign.center : TextAlign.start,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: nameSize,
              fontWeight: FontWeight.w400,
              height: 1.25,
              letterSpacing: 0.1,
              color: AppColors.warmMid,
            ),
          ),
        ),
        const SizedBox(height: 14),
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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.paper,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.sage.withValues(alpha: 0.36),
                  width: 1,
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
                    padding: const EdgeInsets.symmetric(horizontal: 7),
                    child: Icon(
                      Icons.favorite_rounded,
                      size: 12,
                      color: AppColors.sage.withValues(alpha: 0.65),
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
        _fadeRise(
          context: context,
          animation: _loaderFade,
          offsetY: 6,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: centered
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
            children: [
              Text(
                'Loading...',
                textAlign: centered ? TextAlign.center : TextAlign.start,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w400,
                  letterSpacing: 0.15,
                  color: AppColors.warmMid,
                ),
              ),
              const SizedBox(height: 9),
              Align(
                alignment: centered ? Alignment.center : Alignment.centerLeft,
                child: SizedBox(
                  width: barWidth,
                  height: 3.5,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: AnimatedBuilder(
                      animation: _progressFill,
                      builder: (context, _) => LinearProgressIndicator(
                        value: _progressFill.value,
                        backgroundColor: AppColors.warmBorder.withValues(
                          alpha: 0.42,
                        ),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.sage,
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

    return Stack(
      fit: StackFit.expand,
      children: [
        // Serene warm ivory parchment ground with a soft sunlit center glow.
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, -0.08),
              radius: 0.95,
              colors: [AppColors.paper, AppColors.parchment, AppColors.cream],
              stops: [0.0, 0.55, 1.0],
            ),
          ),
        ),

        // Language controls stay separate from the memorial lockup.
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

              // Responsive memorial lockup: split on desktop, stacked on mobile.
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(32, 0, 32, 28),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: isDesktop ? 820 : 440,
                      ),
                      child: MediaQuery.withClampedTextScaling(
                        maxScaleFactor: 1.15,
                        child: Flex(
                          direction: isDesktop
                              ? Axis.horizontal
                              : Axis.vertical,
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            buildCrest(),
                            SizedBox(
                              width: isDesktop ? 40 : 0,
                              height: isDesktop ? 0 : 10,
                            ),
                            if (isDesktop)
                              Flexible(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 440,
                                  ),
                                  child: buildIdentity(centered: false),
                                ),
                              )
                            else
                              buildIdentity(centered: true),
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
