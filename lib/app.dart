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

  const NanayAnitaApp({super.key, this.guideController});

  @override
  Widget build(BuildContext context) {
    // Global app state lives here. Feature controllers (Home/Gallery/
    // Words/Condolences) stay explicitly injected via `HomePage`'s
    // composition root so `HomeShell` remains directly testable with
    // constructor injection — see `test/header_scroll_test.dart`.
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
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
          final mq = MediaQuery.of(context);
          if (mq.size.width < Responsive.mobileBreakpoint) {
            final widthFactor = mq.size.width < 380
                ? 0.90
                : (mq.size.width < 430 ? 0.94 : 1.0);
            final effectiveScale =
                (mq.textScaler.scale(1.0) * widthFactor).clamp(0.85, 1.15);
            return MediaQuery(
              data: mq.copyWith(
                textScaler: TextScaler.linear(effectiveScale),
              ),
              child: child,
            );
          }
          return child;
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
