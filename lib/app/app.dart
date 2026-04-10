import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:losslesso/l10n/app_localizations.dart';
import '../core/routing/app_router.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/theme_provider.dart';

class LosslessoApp extends ConsumerWidget {
  const LosslessoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeType = ref.watch(themeProvider);
    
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
      default:
        activeTheme = AppTheme.dark();
        break;
    }

    return MaterialApp.router(
      title: 'LOSSLESSO',
      theme: activeTheme,
      debugShowCheckedModeBanner: false,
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
