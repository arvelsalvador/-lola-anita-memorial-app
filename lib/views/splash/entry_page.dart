import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nita/controllers/guide_controller.dart';
import 'package:nita/controllers/home_controller.dart';
import 'package:nita/core/constants/app_constants.dart';
import 'package:nita/core/localization/language_provider.dart';
import 'package:nita/core/ui/responsive.dart';
import 'package:nita/core/utils/guide_art_precache.dart';
import 'package:nita/core/utils/navigation.dart';
import 'package:nita/views/guide/guide_choice_dialog.dart';
import 'package:nita/views/home/home_page.dart';
import 'package:nita/views/splash/visitor_gate_form.dart';
import 'package:nita/widgets/app_brand_bar.dart';
import 'package:nita/widgets/curved_memorial_header.dart';
import 'package:nita/widgets/framed_memorial_portrait.dart';
import 'package:nita/widgets/ornament_divider.dart';

/// The entry screen shown once to new visitors: collects name and address,
/// and upon submission presents the Guide-choice popup on the same page
/// before fading to Home.
class EntryPage extends StatefulWidget {
  const EntryPage({super.key});

  @override
  State<EntryPage> createState() => _EntryPageState();
}

class _EntryPageState extends State<EntryPage> {
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    // The splash already warms these, but keep the dialog safe when this page
    // is opened on its own (deep test harness, future routes). Cache hits make
    // the repeat call effectively free.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      precacheGuideArt(context);
    });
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

    // Both buttons close popup and go to Home immediately.
    Navigator.of(context).pushAndRemoveUntil(
      fadeRoute(const HomePage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    final lang = context.watch<LanguageProvider>();
    const grandmother = HomeController.grandmother;

    return Scaffold(
      backgroundColor: AppColors.warmDark,
      body: Column(
        children: [
          const AppBrandBar(),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.darkSoot.withValues(alpha: 0.94),
                    AppColors.darkEmber.withValues(alpha: 0.84),
                    AppColors.warmDark.withValues(alpha: 0.70),
                  ],
                ),
              ),
              child: SafeArea(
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
                                    padding: const EdgeInsets.only(right: 48),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        CurvedMemorialHeader(
                                          text: lang.t(
                                            'tribute_in_loving_memory',
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        const FramedMemorialPortrait(size: 118),
                                        const SizedBox(height: 22),
                                        Text(
                                          grandmother.name,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            fontFamily: 'PlayfairDisplay',
                                            fontFamilyFallback: [
                                              'Times New Roman',
                                              'serif',
                                            ],
                                            fontSize: 32,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.cream,
                                            height: 1.15,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          '${grandmother.birthYear}  •  ${grandmother.passingYear}',
                                          style: const TextStyle(
                                            fontFamily: 'Inter',
                                            fontSize: 14,
                                            color: AppColors.goldLight,
                                            letterSpacing: 3,
                                            fontWeight: FontWeight.w300,
                                          ),
                                        ),
                                        const SizedBox(height: 18),
                                        const OrnamentDivider(
                                          lineLength: 100,
                                          lineAlpha: 0.4,
                                        ),
                                        const SizedBox(height: 18),
                                        ConstrainedBox(
                                          constraints: const BoxConstraints(
                                            maxWidth: 360,
                                          ),
                                          child: Text(
                                            lang.t('splash_quote'),
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                              fontFamily: 'PlayfairDisplay',
                                              fontFamilyFallback: [
                                                'Times New Roman',
                                                'serif',
                                              ],
                                              fontStyle: FontStyle.italic,
                                              fontSize: 15.5,
                                              color: AppColors.petalBlush,
                                              height: 1.6,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 440,
                                  ),
                                  child: VisitorGateForm(
                                    onEntered: _handleEntered,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 420),
                            child: VisitorGateForm(onEntered: _handleEntered),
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
