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
  if (kDebugMode) {
    LanguageProvider.debugCheckTranslationKeysMatch();
  }
  final guideController = await GuideController.create();
  runApp(NanayAnitaApp(guideController: guideController));
}
