import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/di/service_locator.dart';
import 'design/app_theme.dart';
import 'il8n/app_localizations.dart';
import 'routes/route.dart';
import 'state/locale_state.dart';
import 'state/theme_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Preferences are read once and handed to everything that needs them, so the
  // first frame already has the right language, theme and session.
  final prefs = await SharedPreferences.getInstance();
  await Future.wait([
    LocaleState.ensureLoaded(prefs),
    ThemeState.ensureLoaded(prefs),
  ]);
  final services = await ServiceLocator.bootstrap(prefs: prefs);

  runApp(NichollsflutApp(services: services));
}

class NichollsflutApp extends StatefulWidget {
  final ServiceLocator services;

  const NichollsflutApp({super.key, required this.services});

  @override
  State<NichollsflutApp> createState() => _NichollsflutAppState();
}

class _NichollsflutAppState extends State<NichollsflutApp> {
  late final AppRouter _appRouter = AppRouter(
    tokenStore: widget.services.tokenStore,
  );

  @override
  void dispose() {
    _appRouter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Theme and locale are the only two things that rebuild the whole tree, so
    // they sit as high as possible and nothing below has to care.
    return AppServices(
      services: widget.services,
      child: ValueListenableBuilder<bool>(
        valueListenable: ThemeState.notifier,
        builder: (context, isDark, _) {
          return ValueListenableBuilder<Locale>(
            valueListenable: LocaleState.notifier,
            builder: (context, locale, _) {
              return MaterialApp.router(
                debugShowCheckedModeBanner: false,
                onGenerateTitle: (context) => 'Nichollsflut',
                locale: locale,
                supportedLocales: AppLocalizations.supportedLocales,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
                theme: AppTheme.light(),
                darkTheme: AppTheme.dark(),
                routerConfig: _appRouter.router,
              );
            },
          );
        },
      ),
    );
  }
}

/// Makes the dependency graph reachable from the widget tree.
///
/// Screens read `AppServices.of(context).authRepository` rather than touching
/// the singleton, which is what lets a test pump a screen with fake
/// repositories and no global setup.
class AppServices extends InheritedWidget {
  final ServiceLocator services;

  const AppServices({
    super.key,
    required this.services,
    required super.child,
  });

  static ServiceLocator of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppServices>();
    assert(scope != null, 'No AppServices found in the widget tree.');
    return scope!.services;
  }

  @override
  bool updateShouldNotify(AppServices oldWidget) =>
      services != oldWidget.services;
}
