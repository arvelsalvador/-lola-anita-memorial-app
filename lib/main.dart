import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:nanay_anita/core/constants/app_constants.dart';
import 'package:nanay_anita/core/localization/language_provider.dart';
import 'package:nanay_anita/controllers/guide_controller.dart';
import 'package:nanay_anita/app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.paper,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  // Run independent startup reads concurrently: language is needed for frame 0
  // of SplashPage, and GuideController.hasEnteredInfo is needed immediately
  // after frame 1 (and synchronously on /home deep links).
  final (guideController, languageProvider) = await (
    GuideController.create(),
    LanguageProvider.create(),
  ).wait;

  runApp(
    NanayAnitaApp(
      guideController: guideController,
      languageProvider: languageProvider,
    ),
  );

  // Defer debug-only translation key verification until after the first frame
  // so it never blocks app startup.
  if (kDebugMode) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      LanguageProvider.debugCheckTranslationKeysMatch();
    });
  }
}
