import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nita/controllers/guide_controller.dart';
import 'package:nita/core/constants/app_constants.dart';
import 'package:nita/core/constants/app_routes.dart';
import 'package:nita/core/localization/language_provider.dart';
import 'package:nita/core/ui/responsive.dart';
import 'package:nita/views/home/home_page.dart';
import 'package:nita/views/splash/entry_page.dart';
import 'package:nita/views/splash/splash_page.dart';

class LolaApp extends StatelessWidget {
  final GuideController? guideController;

  const LolaApp({super.key, this.guideController});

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
        theme: ThemeData(
          scaffoldBackgroundColor: AppColors.cream,
          // Body voice: Inter (open SF Pro stand-in) carries all body copy as
          // the base family; Playfair Display is applied at display/heading
          // call sites. Sans fallback chain for body text.
          fontFamily: 'Inter',
          fontFamilyFallback: const [
            '-apple-system',
            'Inter',
            'Helvetica Neue',
            'Arial',
            'sans-serif',
          ],
          colorScheme: ColorScheme.fromSeed(seedColor: AppColors.rose),
          hoverColor: AppColors.gold.withValues(alpha: 0.08),
          focusColor: AppColors.gold.withValues(alpha: 0.14),
          splashColor: AppColors.rose.withValues(alpha: 0.12),
          highlightColor: AppColors.rose.withValues(alpha: 0.06),
          scrollbarTheme: ScrollbarThemeData(
            thumbColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.hovered) ||
                  states.contains(WidgetState.dragged)) {
                return AppColors.warmMid.withValues(alpha: 0.55);
              }
              return AppColors.muted.withValues(alpha: 0.30);
            }),
            radius: const Radius.circular(6),
            thickness: const WidgetStatePropertyAll<double>(6.0),
          ),
          tooltipTheme: TooltipThemeData(
            decoration: BoxDecoration(
              color: AppColors.charcoal.withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.gold.withValues(alpha: 0.3),
                width: 0.6,
              ),
            ),
            textStyle: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              color: AppColors.linen,
            ),
          ),
          pageTransitionsTheme: const PageTransitionsTheme(
            builders: {
              TargetPlatform.android: _NoTransitionsBuilder(),
              TargetPlatform.iOS: _NoTransitionsBuilder(),
              TargetPlatform.linux: _NoTransitionsBuilder(),
              TargetPlatform.macOS: _NoTransitionsBuilder(),
              TargetPlatform.windows: _NoTransitionsBuilder(),
              TargetPlatform.fuchsia: _NoTransitionsBuilder(),
            },
          ),
          useMaterial3: true,
        ),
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

class _NoTransitionsBuilder extends PageTransitionsBuilder {
  const _NoTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return child;
  }
}
