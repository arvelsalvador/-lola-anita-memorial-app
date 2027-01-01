import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nanay_anita/controllers/guide_controller.dart';
import 'package:nanay_anita/controllers/home_controller.dart';
import 'package:nanay_anita/core/constants/app_constants.dart';
import 'package:nanay_anita/core/ui/responsive.dart';
import 'package:nanay_anita/core/utils/guide_art_precache.dart';
import 'package:nanay_anita/core/utils/motion.dart';
import 'package:nanay_anita/core/utils/navigation.dart';
import 'package:nanay_anita/views/guide/guide_choice_dialog.dart';
import 'package:nanay_anita/views/home/home_page.dart';
import 'package:nanay_anita/views/splash/visitor_gate_form.dart';
import 'package:nanay_anita/widgets/app_brand_bar.dart';
import 'package:nanay_anita/widgets/install_app_dialog.dart';
import 'package:nanay_anita/widgets/page_entrance_beat.dart';

/// The entry screen shown once to new visitors: collects name and address,
/// and upon submission presents the Guide-choice popup on the same page
/// before fading to Home.
class EntryPage extends StatefulWidget {
  const EntryPage({super.key});

  @override
  State<EntryPage> createState() => _EntryPageState();
}

class _EntryPageState extends State<EntryPage>
    with SingleTickerProviderStateMixin {
  bool _submitting = false;
  late final AnimationController _entranceController;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: animationsDisabled()
          ? AppMotion.reducedFade
          : AppMotion.homeEntrance,
    )..forward();
    // The splash already warms these, but keep the dialog safe when this page
    // is opened on its own (deep test harness, future routes). Cache hits make
    // the repeat call effectively free.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      precacheGuideChoiceArt(context);
      precacheHomeHeroArt(context);
      unawaited(showInstallPromptIfEligible(context));
    });
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  Future<void> _handleEntered() async {
    if (_submitting || !mounted) return;
    setState(() => _submitting = true);

    final guideController = context.read<GuideController>();
    guideController.setHasEnteredInfo(true);

    // Show the guide-choice popup on the same page
    final wantsGuide = await showGuideChoiceDialog(context);
    guideController.setGuideChoice(wantsGuide);

    if (!mounted) return;

    // Both buttons close popup and dissolve seamlessly into Home.
    Navigator.of(context).pushAndRemoveUntil(
      splashHandoffRoute(const HomePage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    const grandmother = HomeController.grandmother;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Column(
        children: [
          const AppBrandBar(),
          Expanded(
            child: SafeArea(
              top: false,
              child: Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: isDesktop ? 40 : 24,
                    vertical: 28,
                  ),
                  child: isDesktop
                      ? ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 940),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 40),
                                  child: PageEntranceBeat(
                                    animation: _entranceController,
                                    begin: 0.06,
                                    end: 0.72,
                                    offsetY: 26,
                                    beginScale: 0.94,
                                    child: const SizedBox(
                                      height: 520,
                                      child: NanayAnitaHeroHeader(
                                        model: grandmother,
                                        showBackdrop: false,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 440,
                                ),
                                child: PageEntranceBeat(
                                  animation: _entranceController,
                                  begin: 0.22,
                                  end: 0.88,
                                  offsetY: 20,
                                  beginScale: 0.97,
                                  child: VisitorGateForm(
                                    onEntered: _handleEntered,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: PageEntranceBeat(
                            animation: _entranceController,
                            begin: 0.08,
                            end: 0.78,
                            offsetY: 22,
                            beginScale: 0.96,
                            child: VisitorGateForm(
                              onEntered: _handleEntered,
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
  }
}
