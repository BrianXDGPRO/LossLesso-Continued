import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:losslesso/l10n/app_localizations.dart';
import '../core/preferences/app_preferences_provider.dart';
import '../core/routing/app_router.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/theme_provider.dart';

class LosslessoApp extends ConsumerWidget {
  const LosslessoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeType = ref.watch(themeProvider);
    final appPrefs = ref.watch(appPreferencesProvider);
    
    ThemeData activeTheme;
    switch (themeType) {
      case AppThemeType.light:
        activeTheme = AppTheme.light();
        break;
      case AppThemeType.banana:
        activeTheme = AppTheme.banana();
        break;
      case AppThemeType.oled:
        activeTheme = AppTheme.oled();
        break;
      case AppThemeType.dark:
        activeTheme = AppTheme.dark();
        break;
    }

    return MaterialApp.router(
      title: 'LOSSLESSO',
      theme: activeTheme,
      locale: appPrefs.languageMode == AppLanguageMode.system ? null : Locale(appPrefs.languageMode.key),
      debugShowCheckedModeBanner: false,
      scrollBehavior: const _StrictScrollBehavior(),
      routerConfig: AppRouter.router,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      localeResolutionCallback: (locale, supportedLocales) {
        if (locale != null) {
          if (locale.languageCode == 'es') {
            return const Locale('es');
          }
        }
        return const Locale('en');
      },
    );
  }
}

class _StrictScrollBehavior extends MaterialScrollBehavior {
  const _StrictScrollBehavior();

  @override
  Widget buildOverscrollIndicator(BuildContext context, Widget child, ScrollableDetails details) {
    return child;
  }

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const ClampingScrollPhysics();
  }
}
