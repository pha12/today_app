import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'state/app_state.dart';
import 'state/language_state.dart';
import 'theme/today_theme.dart';
import 'ui/pages/ads_page.dart';
import 'ui/pages/login_page.dart';
import 'ui/shell/app_shell.dart';

class TodayApp extends StatefulWidget {
  const TodayApp({super.key});

  @override
  State<TodayApp> createState() => _TodayAppState();
}

class _TodayAppState extends State<TodayApp> {
  final appState = AppState();
  final languageState = LanguageState();
  late final Future<void> _init;

  @override
  void initState() {
    super.initState();
    _init = Future.wait([
      appState.loadProfile(),
      appState.loadProductsAndCategoriesFromApi(),
    ]).then((_) {});
  }

  @override
  void dispose() {
    appState.dispose();
    languageState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LanguageScope(
      notifier: languageState,
      child: AppStateScope(
        notifier: appState,
        child: FutureBuilder(
          future: _init,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return MaterialApp(
                debugShowCheckedModeBanner: false,
                title: 'todayonline',
                theme: TodayTheme.light(),
                locale: languageState.locale,
                supportedLocales: const [Locale('fr'), Locale('en')],
                localizationsDelegates: const [
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                home: const _SplashLoading(),
              );
            }
            
            // Afficher d'abord la page publicité, puis login
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              title: 'todayonline',
              theme: TodayTheme.light(),
              locale: languageState.locale,
              supportedLocales: const [Locale('fr'), Locale('en')],
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              home: const _InitialFlow(),
            );
          },
        ),
      ),
    );
  }
}

class _SplashLoading extends StatelessWidget {
  const _SplashLoading();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}

class _InitialFlow extends StatefulWidget {
  const _InitialFlow();

  @override
  State<_InitialFlow> createState() => _InitialFlowState();
}

class _InitialFlowState extends State<_InitialFlow> {
  bool _showAds = true;

  @override
  void initState() {
    super.initState();
    // Afficher la page publicité pendant 3 secondes, puis aller au login
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() => _showAds = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    
    if (_showAds) {
      return const AdsPage();
    }
    
    // Si un profil existe, aller directement à l'app principale
    if (app.profile != null) {
      return const AppShell();
    }
    
    // Sinon, afficher la page de login
    return const LoginPage();
  }
}

