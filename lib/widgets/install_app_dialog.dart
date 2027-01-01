import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nanay_anita/controllers/install_prompt_controller.dart';
import 'package:nanay_anita/core/constants/app_constants.dart';
import 'package:nanay_anita/core/localization/language_provider.dart';
import 'package:nanay_anita/core/theme/app_design_tokens.dart';
import 'package:nanay_anita/core/utils/image_decode.dart';
import 'package:nanay_anita/core/utils/motion.dart';
import 'package:nanay_anita/widgets/pressable_scale.dart';
import 'package:nanay_anita/widgets/qr_code_box.dart';

/// Pause before the download pop-up appears after opening the site.
const Duration _installPromptDelay = Duration(seconds: 2);

/// Shows the download pop-up after a 2-second delay on mobile phone web visits,
/// unless the app is already installed or the visitor tapped "Don't show this
/// again". Completely disabled on PC/desktop, tablets, and native builds.
Future<void> showInstallPromptIfEligible(BuildContext context) async {
  final controller = InstallPromptController.shared;
  if (!controller.isEligibleDevice) return;

  try {
    controller.start();

    await Future<void>.delayed(_installPromptDelay);
    if (!context.mounted || !controller.isEligibleDevice) return;

    if (!await _waitForCurrentRoute(context)) return;

    final shouldShow = await controller.canShowPrompt();
    if (!shouldShow || !context.mounted) return;

    controller.markShown();
    await _presentInstallDialog(context, controller: controller);
  } catch (error) {
    debugPrint('InstallPrompt: could not show invitation ($error)');
  }
}

/// Opens the clean QR + "I-download Ngayon" pop-up card whenever the visitor
/// taps the Download App button on a mobile phone. No-op on non-phone devices.
Future<void> handleManualInstallTap(BuildContext context) async {
  final controller = InstallPromptController.shared;
  if (!controller.isEligibleDevice || !context.mounted) return;
  controller.start();
  await _presentInstallDialog(context, controller: controller, manual: true);
}

/// Alias used by the Settings menu entry.
Future<void> showInstallPromptManually(BuildContext context) async {
  await handleManualInstallTap(context);
}

String _resolveAppUrl() {
  if (kIsWeb) {
    final origin = Uri.base.origin;
    if (origin.startsWith('http://') || origin.startsWith('https://')) {
      return origin;
    }
  }
  return 'https://nanay-anita.app';
}

Future<void> _presentInstallDialog(
  BuildContext context, {
  required InstallPromptController controller,
  bool manual = false,
}) async {
  await showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: AppColors.viewerBackground.withValues(alpha: 0.56),
    transitionDuration: AppMotion.modalEnter,
    transitionBuilder: AppMotion.modalTransitionBuilder,
    pageBuilder: (dialogContext, _, _) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 368),
            child: Material(
              color: Colors.transparent,
              child: InstallAppDialog(
                iosInstructions: controller.needsIosInstructions,
                hasNativePrompt: controller.hasDeferredPrompt,
                appUrl: _resolveAppUrl(),
                onInstall: () async {
                  await controller.triggerInstall();
                  if (dialogContext.mounted) {
                    Navigator.of(dialogContext).pop();
                  }
                },
                onNotNow: () {
                  Navigator.of(dialogContext).pop();
                },
                onDontShowAgain: manual
                    ? null
                    : () async {
                        Navigator.of(dialogContext).pop();
                        await controller.dismissForever();
                      },
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// Waits until the host route is the top route (avoids stacking over dialogs).
Future<bool> _waitForCurrentRoute(BuildContext context) async {
  for (var attempt = 0; attempt < 60; attempt++) {
    if (!context.mounted) return false;
    if (ModalRoute.of(context)?.isCurrent ?? false) return true;
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }
  return false;
}

/// Clean rounded white pop-up card for downloading/installing Nanay Anita:
/// circular portrait, app name & lineage subtitle, "I-download ang App"
/// heading, scannable QR code, primary olive "I-download Ngayon" button,
/// and "Mamaya na" dismiss link. On iOS/Safari (or browsers without a native
/// install prompt), tapping "I-download Ngayon" reveals the 2-step guide.
class InstallAppDialog extends StatefulWidget {
  const InstallAppDialog({
    super.key,
    required this.iosInstructions,
    this.hasNativePrompt = true,
    this.appUrl = 'https://nanay-anita.app',
    required this.onInstall,
    required this.onNotNow,
    this.onDontShowAgain,
  });

  /// True on iPhone/iPad Safari, where the browser has no install prompt.
  final bool iosInstructions;

  /// True when Chrome/Android has a captured `beforeinstallprompt` event ready.
  final bool hasNativePrompt;

  /// Live app URL encoded into the scannable QR code.
  final String appUrl;

  /// Opens the browser's native install prompt.
  final VoidCallback onInstall;

  /// Closes the pop-up card.
  final VoidCallback onNotNow;

  /// Optional permanent dismiss action ("Don't show this again").
  final VoidCallback? onDontShowAgain;

  @override
  State<InstallAppDialog> createState() => _InstallAppDialogState();
}

class _InstallAppDialogState extends State<InstallAppDialog> {
  bool _showingSteps = false;

  void _handlePrimaryTap() {
    if (!widget.iosInstructions && widget.hasNativePrompt) {
      widget.onInstall();
      return;
    }
    if (_showingSteps) {
      widget.onNotNow();
      return;
    }
    setState(() => _showingSteps = true);
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider?>();
    final isEnglish = lang?.isEnglish ?? false;
    final isBicol = lang?.isBicol ?? false;

    final lineageSubtitle = isEnglish
        ? 'The Lineage of the Lumbao Family'
        : (isBicol
              ? 'An Lahi kan Pamilyang Lumbao'
              : 'Ang Lahi ng Pamilyang Lumbao');
    final heading = isEnglish
        ? 'Download the App'
        : (isBicol ? 'I-download an App' : 'I-download ang App');
    final description = isEnglish
        ? 'Scan the QR code with your camera, or tap the button to install on your phone.'
        : (isBicol
              ? 'I-scan an QR code gamit an camera, o pinduton an button tanganing mai-install sa saimong telepono.'
              : 'I-scan ang QR code gamit ang camera, o i-tap ang button para i-install sa iyong telepono.');
    final primaryLabel = _showingSteps
        ? (isEnglish ? 'Got it' : (isBicol ? 'Nasabotan ko' : 'Naiintindihan ko'))
        : (isEnglish
              ? 'Download Now'
              : (isBicol ? 'I-download Ngonian' : 'I-download Ngayon'));
    final dismissLabel = isEnglish
        ? 'Not now'
        : (isBicol ? 'Atiyan na' : 'Mamaya na');
    final dontShowLabel = isEnglish
        ? "Don't show this again"
        : (isBicol ? 'Dai na ipahiling giraray' : 'Huwag nang ipakita muli');

    final step1Text = widget.iosInstructions
        ? (isEnglish
              ? 'Tap the Share icon at the bottom of Safari'
              : (isBicol
                    ? 'Pinduton an Share icon sa ibaba kan Safari'
                    : 'Pindutin ang Share icon sa ibaba ng Safari'))
        : (isEnglish
              ? 'Tap the browser menu icon (⋮) at the top'
              : (isBicol
                    ? 'Pinduton an menu icon (⋮) kan browser sa itaas'
                    : 'Pindutin ang menu icon (⋮) ng browser sa itaas'));
    final step2Text = widget.iosInstructions
        ? (isEnglish
              ? 'Tap "Add to Home Screen", then tap Add'
              : (isBicol
                    ? 'Pilion an "Add to Home Screen", dangan pinduton an Add'
                    : 'Piliin ang "Add to Home Screen" at pindutin ang Add'))
        : (isEnglish
              ? 'Select "Install app" or "Add to Home screen"'
              : (isBicol
                    ? 'Pilion an "Install app" o "Add to Home screen"'
                    : 'Piliin ang "Install app" o "Add to Home screen"'));

    return Container(
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(24),
        border: AppBorders.hairline,
        boxShadow: [
          BoxShadow(
            color: AppColors.warmDark.withValues(alpha: 0.22),
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 26, 24, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Circular portrait of Nanay Anita.
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.cream,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.warmDark.withValues(alpha: 0.10),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      AppAssets.nanayPortrait,
                      fit: BoxFit.cover,
                      alignment: const Alignment(0, -0.2),
                      cacheWidth: ImageDecode.width(72, context),
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Nanay Anita',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'PlayfairDisplay',
                    fontFamilyFallback: ['Times New Roman', 'serif'],
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                    letterSpacing: -0.2,
                    color: AppColors.warmDeep,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  lineageSubtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w400,
                    color: AppColors.warmMid,
                  ),
                ),

                const SizedBox(height: 16),

                Text(
                  heading,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'PlayfairDisplay',
                    fontFamilyFallback: ['Times New Roman', 'serif'],
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.3,
                    height: 1.15,
                    color: AppColors.warmDeep,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  description,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13.5,
                    height: 1.5,
                    color: AppColors.warmMid,
                  ),
                ),

                const SizedBox(height: 18),

                // Scannable QR code (or 2-step guide after tapping on iOS/fallback).
                AnimatedSwitcher(
                  duration: AppMotion.fast,
                  child: _showingSteps
                      ? Container(
                          key: const ValueKey('install-steps'),
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.cream,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: AppColors.border,
                              width: 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              _InstallStepRow(
                                stepNumber: '1',
                                text: step1Text,
                              ),
                              const SizedBox(height: 10),
                              _InstallStepRow(
                                stepNumber: '2',
                                text: step2Text,
                              ),
                            ],
                          ),
                        )
                      : Container(
                          key: const ValueKey('install-qr'),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.cream,
                            borderRadius: BorderRadius.circular(22),
                            border: AppBorders.hairline,
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: QrCodeBox(
                              data: widget.appUrl,
                              size: 164,
                            ),
                          ),
                        ),
                ),

                const SizedBox(height: 20),

                // Primary sage pill button ("I-download Ngayon").
                PressableScale(
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton(
                      onPressed: _handlePrimaryTap,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.sage,
                        foregroundColor: AppColors.linen,
                        shape: const StadiumBorder(),
                        elevation: 0,
                      ),
                      child: Text(
                        primaryLabel,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 15.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.1,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // Dismiss button ("Mamaya na").
                PressableScale(
                  child: SizedBox(
                    width: double.infinity,
                    height: 42,
                    child: TextButton(
                      onPressed: widget.onNotNow,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.warmMid,
                        shape: const StadiumBorder(),
                      ),
                      child: Text(
                        dismissLabel,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),

                if (widget.onDontShowAgain != null) ...[
                  const SizedBox(height: 2),
                  PressableScale(
                    child: SizedBox(
                      width: double.infinity,
                      height: 38,
                      child: TextButton(
                        onPressed: widget.onDontShowAgain,
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.muted,
                          shape: const StadiumBorder(),
                        ),
                        child: Text(
                          dontShowLabel,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Top-right circular close (×) button.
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
                  onTap: widget.onNotNow,
                  child: const SizedBox(
                    width: 40,
                    height: 40,
                    child: Center(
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
          ),
        ],
      ),
    );
  }
}

class _InstallStepRow extends StatelessWidget {
  const _InstallStepRow({
    required this.stepNumber,
    required this.text,
  });

  final String stepNumber;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: AppColors.sage.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            stepNumber,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.sageDeep,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              height: 1.35,
              fontWeight: FontWeight.w500,
              color: AppColors.warmDark,
            ),
          ),
        ),
      ],
    );
  }
}
