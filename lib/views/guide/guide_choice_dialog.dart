import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nanay_anita/core/constants/app_constants.dart';
import 'package:nanay_anita/core/localization/language_provider.dart';
import 'package:nanay_anita/core/theme/app_design_tokens.dart';
import 'package:nanay_anita/core/utils/image_decode.dart';
import 'package:nanay_anita/core/utils/guide_art_precache.dart';
import 'package:nanay_anita/core/utils/motion.dart';
import 'package:nanay_anita/views/guide/guide_content.dart';
import 'package:nanay_anita/widgets/pressable_scale.dart';

/// Shows the guide-choice popup as a modal dialog with a dark scrim,
/// cream ornamental card, waving mascot on the left, left-aligned title & body,
/// warm brown pill action button with arrow, and a top-right close button.
///
/// Returns true if the user tapped "Yes, show me", false if "No, thanks" or 'X'.
Future<bool> showGuideChoiceDialog(BuildContext context) async {
  final result = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: false,
    barrierColor: AppColors.viewerBackground.withValues(alpha: 0.60),
    barrierLabel: 'Guide choice',
    transitionDuration: AppMotion.modalEnter,
    transitionBuilder: AppMotion.modalTransitionBuilder,
    pageBuilder: (context, anim1, anim2) => const _GuideChoiceDialogWidget(),
  );

  return result ?? false;
}

class _GuideChoiceDialogWidget extends StatefulWidget {
  const _GuideChoiceDialogWidget();

  @override
  State<_GuideChoiceDialogWidget> createState() =>
      _GuideChoiceDialogWidgetState();
}

class _GuideChoiceDialogWidgetState extends State<_GuideChoiceDialogWidget> {
  bool _closing = false;

  void _close(bool wantsGuide) {
    if (_closing || !mounted) return;
    _closing = true;
    Navigator.of(context).pop(wantsGuide);
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final media = MediaQuery.sizeOf(context);
    final isCompact = media.width < 400;

    return PopScope<bool>(
      canPop: false,
      child: Center(
        child: Material(
          color: Colors.transparent,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.paper,
                borderRadius: BorderRadius.circular(24),
                border: AppBorders.hairline,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.warmDark.withValues(alpha: 0.18),
                    blurRadius: 28,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Stack(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        isCompact ? 16 : 24,
                        isCompact ? 20 : 24,
                        isCompact ? 16 : 24,
                        isCompact ? 16 : 22,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Left Mascot
                          SizedBox(
                            width: isCompact ? 92 : 148,
                            child: Image.asset(
                              GuideArt.wave.asset,
                              height: isCompact ? 148 : 204,
                              fit: BoxFit.contain,
                              alignment: Alignment.bottomCenter,
                              cacheWidth: ImageDecode.width(
                                isCompact ? 92 : 148,
                                context,
                              ),
                              gaplessPlayback: true,
                              frameBuilder: guideArtFrameBuilder,
                            ),
                          ),
                          SizedBox(width: isCompact ? 12 : 20),

                          // Right Column: Title, Body, Action buttons
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: EdgeInsets.only(
                                    right: isCompact ? 42 : 44,
                                  ),
                                  child: Text(
                                    lang.t('guide_choice_title'),
                                    style: TextStyle(
                                      fontFamily: 'PlayfairDisplay',
                                      fontSize: isCompact ? 18 : 22,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.warmDeep,
                                      height: 1.15,
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                ),
                                SizedBox(height: isCompact ? 8 : 10),

                                // Body
                                Text(
                                  lang.t('guide_choice_body'),
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: isCompact ? 13 : 14,
                                    color: AppColors.warmDark,
                                    height: 1.5,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                                SizedBox(height: isCompact ? 14 : 18),

                                PressableScale(
                                  child: SizedBox(
                                    width: double.infinity,
                                    height: isCompact ? 48 : 50,
                                    child: ElevatedButton(
                                      onPressed: () => _close(true),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.sage,
                                        foregroundColor: AppColors.linen,
                                        shape: const StadiumBorder(),
                                        elevation: 0,
                                        shadowColor: Colors.transparent,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Flexible(
                                            child: Text(
                                              lang.t('guide_choice_yes'),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontFamily: 'Inter',
                                                fontSize: isCompact ? 13.5 : 15,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.linen,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          const Icon(
                                            Icons.arrow_forward_rounded,
                                            size: 18,
                                            color: AppColors.linen,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),

                                // Secondary text button
                                Center(
                                  child: PressableScale(
                                    child: TextButton(
                                      onPressed: () => _close(false),
                                      style: TextButton.styleFrom(
                                        foregroundColor: AppColors.warmMid,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 6,
                                          horizontal: 14,
                                        ),
                                        minimumSize: const Size(0, 36),
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      child: Text(
                                        lang.t('guide_choice_no'),
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: isCompact ? 13 : 14,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.warmMid,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    Positioned(
                      top: 12,
                      right: 12,
                      child: PressableScale(
                        child: Material(
                          color: AppColors.cream,
                          shape: CircleBorder(
                            side: BorderSide(
                              color: AppColors.stoneBorder,
                              width: AppBorders.hairlineWidth,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            mouseCursor: SystemMouseCursors.click,
                            onTap: () => _close(false),
                            child: const SizedBox(
                              width: 40,
                              height: 40,
                              child: Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: AppColors.warmDeep,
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
          ),
        ),
      ),
    );
  }
}
