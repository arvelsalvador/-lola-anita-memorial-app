import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nita/controllers/install_prompt_controller.dart';
import 'package:nita/core/constants/app_constants.dart';
import 'package:nita/core/localization/language_provider.dart';
import 'package:nita/core/ui/responsive.dart';

/// Pause before the invitation appears, so Home can settle first.
const Duration _installPromptDelay = Duration(seconds: 2);

/// How long a browser may take to announce installability after that pause.
const Duration _browserPromptGrace = Duration(seconds: 10);

/// Shows the gentle install invitation once per mobile browser session when
/// the app is not already installed and has not been recently dismissed.
///
/// Does nothing on native builds, desktop browsers, or standalone PWA mode.
Future<void> showInstallPromptIfEligible(BuildContext context) async {
  if (!kIsWeb) return;

  final controller = InstallPromptController.shared;

  try {
    controller.start();

    await Future<void>.delayed(_installPromptDelay);
    if (!context.mounted) return;

    if (!await _waitForHome(context)) return;

    final shouldShow = await controller.canShowPrompt(
      browserWait: _browserPromptGrace,
    );
    if (!shouldShow || !context.mounted) return;

    controller.markShown();
    await _presentInstallSheet(context, controller: controller);
  } catch (error) {
    debugPrint('InstallPrompt: could not show invitation ($error)');
  }
}

/// Handles a manual "I-download ang App" tap (e.g. from the homepage button):
/// - Android / Chrome / Desktop with a saved `beforeinstallprompt` event:
///   immediately triggers the native browser install dialog.
/// - iOS / Safari or browsers without a native prompt: opens the clean
///   install modal with 2-step visual instructions.
Future<void> handleManualInstallTap(BuildContext context) async {
  if (!kIsWeb) return;
  final controller = InstallPromptController.shared;
  controller.start();
  if (controller.isStandalone || !context.mounted) return;

  if (!controller.needsIosInstructions && controller.hasDeferredPrompt) {
    final triggered = await controller.triggerInstall();
    if (triggered || !context.mounted) return;
  }

  await _presentInstallSheet(context, controller: controller, manual: true);
}

/// Opens the install modal on demand (for example from the Settings menu),
/// bypassing the snooze and once-per-session auto-prompt guards.
Future<void> showInstallPromptManually(BuildContext context) async {
  await handleManualInstallTap(context);
}

Future<void> _presentInstallSheet(
  BuildContext context, {
  required InstallPromptController controller,
  bool manual = false,
}) async {
  await Responsive.showAdaptiveModal<void>(
    context: context,
    desktopMaxWidth: 440,
    backgroundColor: AppColors.paper,
    mobileTopRadius: 24,
    builder: (modalContext) {
      return InstallAppDialog(
        iosInstructions: controller.needsIosInstructions,
        hasNativePrompt: controller.hasDeferredPrompt,
        onInstall: () async {
          if (controller.needsIosInstructions ||
              !controller.hasDeferredPrompt) {
            Navigator.of(modalContext).pop();
            return;
          }
          await controller.triggerInstall();
          if (modalContext.mounted) {
            Navigator.of(modalContext).pop();
          }
        },
        onNotNow: () async {
          Navigator.of(modalContext).pop();
          if (!manual) {
            await controller.snooze();
          }
        },
      );
    },
  );
}

/// Waits until Home is the top route again.
///
/// The one-time guided tour is pushed about 1.5 seconds after Home opens, so a
/// strict two-second timer would otherwise stack the install dialog on top of
/// it. Gives up after two minutes instead of holding the page forever.
Future<bool> _waitForHome(BuildContext context) async {
  for (var attempt = 0; attempt < 60; attempt++) {
    if (!context.mounted) return false;
    if (ModalRoute.of(context)?.isCurrent ?? false) return true;
    await Future<void>.delayed(const Duration(seconds: 2));
  }
  return false;
}

/// Clean beige-and-olive install modal / bottom sheet for saving Nanay Anita
/// to the visitor's home screen.
class InstallAppDialog extends StatelessWidget {
  const InstallAppDialog({
    super.key,
    required this.iosInstructions,
    this.hasNativePrompt = true,
    required this.onInstall,
    required this.onNotNow,
  });

  /// True on iPhone/iPad Safari, where the browser has no install prompt.
  final bool iosInstructions;

  /// True when Chrome/Android has a captured `beforeinstallprompt` event ready.
  final bool hasNativePrompt;

  /// Opens the browser prompt, or closes the instruction sheet.
  final VoidCallback onInstall;

  /// Closes the sheet and remembers the dismissal.
  final VoidCallback onNotNow;

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider?>();
    final isEnglish = lang?.isEnglish ?? false;
    final isBicol = lang?.isBicol ?? false;
    final isDesktop = Responsive.isDesktop(context);

    final title = isEnglish
        ? 'Install Nanay Anita App'
        : (isBicol
              ? 'I-download an Nanay Anita App'
              : 'I-download ang Nanay Anita App');
    final description = isEnglish
        ? "Save to your home screen for quick, easy access to Nanay Anita's memories anytime — just like a regular app."
        : (isBicol
              ? 'I-save sa saimong home screen tanganing madaling mabuksan an mga pagromdom ki Nanay Anita maski nuarin.'
              : 'I-save sa iyong home screen para mabilis at madaling mabuksan ang mga alaala ni Nanay Anita anumang oras.');

    final primaryLabel = (iosInstructions || !hasNativePrompt)
        ? (isEnglish ? 'Got it' : (isBicol ? 'Nasabotan ko' : 'Naiintindihan ko'))
        : (isEnglish
              ? 'Install App'
              : (isBicol ? 'I-download an App' : 'I-download ang App'));
    final dismissLabel = isEnglish
        ? 'Not now'
        : (isBicol ? 'Atiyan na' : 'Mamaya na');

    final step1Text = iosInstructions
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
    final step2Text = iosInstructions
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

    final showManualSteps = iosInstructions || !hasNativePrompt;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, isDesktop ? 24 : 12, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (!isDesktop) ...[
              Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.warmBorder.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 18),
            ],

            // Nanay Anita portrait app icon badge.
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.cream,
                    border: Border.all(
                      color: AppColors.sage.withValues(alpha: 0.45),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.warmDark.withValues(alpha: 0.10),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      AppAssets.nanayPortrait,
                      fit: BoxFit.cover,
                      alignment: const Alignment(0, -0.2),
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.home_outlined,
                        size: 32,
                        color: AppColors.sage,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: AppColors.sage,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.paper, width: 2),
                    ),
                    child: const Icon(
                      Icons.download_rounded,
                      size: 14,
                      color: AppColors.linen,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Serif title.
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'PlayfairDisplay',
                fontFamilyFallback: ['Times New Roman', 'serif'],
                fontSize: 22,
                fontWeight: FontWeight.w700,
                height: 1.2,
                color: AppColors.warmDeep,
              ),
            ),

            const SizedBox(height: 8),

            // Description.
            Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 13.5,
                height: 1.5,
                color: AppColors.muted,
              ),
            ),

            if (showManualSteps) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.cream,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border, width: 1),
                ),
                child: Column(
                  children: [
                    _InstallStepRow(
                      stepNumber: '1',
                      icon: iosInstructions
                          ? Icons.ios_share_rounded
                          : Icons.more_vert_rounded,
                      text: step1Text,
                    ),
                    const SizedBox(height: 10),
                    _InstallStepRow(
                      stepNumber: '2',
                      icon: Icons.add_box_outlined,
                      text: step2Text,
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 20),

            // Primary olive-green install button.
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton.icon(
                onPressed: onInstall,
                icon: Icon(
                  showManualSteps
                      ? Icons.check_rounded
                      : Icons.download_rounded,
                  size: 19,
                ),
                label: Text(
                  primaryLabel,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                  ),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.sage,
                  foregroundColor: AppColors.linen,
                  shape: const StadiumBorder(),
                  elevation: 0,
                ),
              ),
            ),

            const SizedBox(height: 8),

            // Dismiss button ("Mamaya na").
            SizedBox(
              width: double.infinity,
              height: 42,
              child: TextButton(
                onPressed: onNotNow,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.muted,
                  shape: const StadiumBorder(),
                ),
                child: Text(
                  dismissLabel,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InstallStepRow extends StatelessWidget {
  const _InstallStepRow({
    required this.stepNumber,
    required this.icon,
    required this.text,
  });

  final String stepNumber;
  final IconData icon;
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
            color: AppColors.sage.withValues(alpha: 0.14),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            stepNumber,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.sage,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Icon(icon, size: 18, color: AppColors.sage),
        const SizedBox(width: 8),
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
