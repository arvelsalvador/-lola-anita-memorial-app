import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nanay_anita/controllers/guide_controller.dart';
import 'package:nanay_anita/core/constants/app_routes.dart';
import 'package:nanay_anita/core/localization/language_provider.dart';
import 'package:nanay_anita/core/theme/app_theme.dart';
import 'package:nanay_anita/core/ui/responsive.dart';
import 'package:nanay_anita/views/home/home_page.dart';
import 'package:nanay_anita/views/splash/entry_page.dart';
import 'package:nanay_anita/views/splash/splash_page.dart';

class NanayAnitaApp extends StatelessWidget {
  final GuideController? guideController;
  final LanguageProvider? languageProvider;

  const NanayAnitaApp({
    super.key,
    this.guideController,
    this.languageProvider,
  });

  @override
  Widget build(BuildContext context) {
    // Global app state lives here. Feature controllers (Home/Gallery/
    // Words/Condolences) stay explicitly injected via `HomePage`'s
    // composition root so `HomeShell` remains directly testable with
    // constructor injection — see `test/header_scroll_test.dart`.
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => languageProvider ?? LanguageProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => guideController ?? GuideController(),
        ),
      ],
      child: MaterialApp(
        title: 'In Loving Memory',
        debugShowCheckedModeBanner: false,
        scrollBehavior: const AppScrollBehavior(),
        theme: AppTheme.light,
        builder: (context, child) {
          if (child == null) return const SizedBox.shrink();
          final width = MediaQuery.sizeOf(context).width;
          if (width >= Responsive.mobileBreakpoint) return child;
          final widthFactor = width < 380
              ? 0.90
              : (width < 430 ? 0.94 : 1.0);
          final baseScale = MediaQuery.textScalerOf(context).scale(1.0);
          final effectiveScale =
              (baseScale * widthFactor).clamp(0.85, 1.15);
          if ((effectiveScale - baseScale).abs() < 0.001) return child;
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(effectiveScale),
            ),
            child: child,
          );
        },
        initialRoute: AppRoutes.splash,
        routes: {
          AppRoutes.splash: (_) => const SplashPage(),
          AppRoutes.entry: (_) => const EntryPage(),
          AppRoutes.home: (_) => const HomePage(),
        },
      ),
    );
  }
}
