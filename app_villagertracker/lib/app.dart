import 'package:app_villagertracker/components/auth_guard.dart';
import 'package:app_villagertracker/screens/add_meeting.dart';
import 'package:app_villagertracker/screens/add_plot.dart';
import 'package:app_villagertracker/screens/community_facilities.dart';
import 'package:app_villagertracker/screens/families.dart';
import 'package:app_villagertracker/screens/home.dart';
import 'package:app_villagertracker/screens/login.dart';
import 'package:app_villagertracker/screens/meetings.dart';
import 'package:app_villagertracker/screens/select_villager.dart';
import 'package:app_villagertracker/screens/welcome.dart';
import 'package:app_villagertracker/services/app_preferences.dart';
import 'package:app_villagertracker/services/secure_storage.dart';
import 'package:app_villagertracker/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Brightness currentBrightness = Brightness.light;
  Locale _locale = const Locale('en');

  AppLogger logger = AppLogger();
  bool _initialized = false;

  void _toggleTheme() async {
    bool dark = currentBrightness == Brightness.dark;
    setState(() {
      currentBrightness = currentBrightness == Brightness.light
          ? Brightness.dark
          : Brightness.light;
    });
    logger.i(currentBrightness);
    await AppPreferences.saveDarkMode(!dark);
  }

  void _toggleLocale() {
    setState(() {
      _locale = _locale.languageCode == "en"
          ? const Locale('hi')
          : const Locale('en');
    });
    AppPreferences.saveLocale(_locale.languageCode);
  }

  late final GoRouter _router;

  Future<void> _checkAuth() async {
    final token = await AuthStorage.instance.getAccessToken();
    final initialLocation = (token != null && token.isNotEmpty)
        ? '/home'
        : '/welcome';

    final user = await AuthStorage.instance.getUser();
    _router = GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(
          path: '/home',
          pageBuilder: (context, state) => MaterialPage(
            key: ValueKey(state.uri.toString()),
            child: AuthGuard(
              child: SelectVillgeScreen(
                toggleTheme: _toggleTheme,
                toggleLocale: _toggleLocale,
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/home/:villageId',
          pageBuilder: (context, state) => MaterialPage(
            child: AuthGuard(
              child: MyHomePage(
                villageId: state.pathParameters['villageId']!,
                userId: user?.userId ?? "officer123",
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/welcome',
          builder: (context, state) => WelcomeScreen(
            toggleTheme: _toggleTheme,
            toggleLocale: _toggleLocale,
          ),
        ),
        GoRoute(
          path: '/welcome/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/meetings/:villageId/:userId',
          pageBuilder: (context, state) => MaterialPage(
            child: AuthGuard(
              child: MeetingScreen(heldBy: state.pathParameters["userId"]!),
            ),
          ),
        ),
        GoRoute(
          path: '/add_meeting/:villageId/:userId',
          pageBuilder: (context, state) => MaterialPage(
            child: AuthGuard(
              child: AddMeetingScreen(
                villageId: state.pathParameters["villageId"]!,
                heldBy: state.pathParameters["userId"]!,
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/community_facilities/:villageId/:userId',
          builder: (context, state) => CommunityFacilitiesScreen(
            villageId: state.pathParameters["villageId"]!,
          ),
        ),
        GoRoute(
          path: '/add_plot/:villageId/:userId',
          builder: (context, state) =>
              AddPlotScreen(villageId: state.pathParameters["villageId"]!),
        ),
        GoRoute(
          path: '/families/:villageId/:userId',
          builder: (context, state) =>
              FamilyScreen(villageId: state.pathParameters["villageId"]!),
        ),
      ],
    );
    setState(() {
      _initialized = true;
    });
  }

  @override
  void initState() {
    super.initState();
    _loadPreferences();
    _checkAuth();
  }

  Future<void> _loadPreferences() async {
    try {
      final dark = await AppPreferences.loadDarkMode();
      final localeCode = await AppPreferences.loadLocale();

      setState(() {
        currentBrightness = dark ? Brightness.dark : Brightness.light;
        _locale = Locale(localeCode);
      });
    } catch (e) {
      setState(() {
        currentBrightness = Brightness.light;
        _locale = const Locale('en');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // While router is not yet initialized, show blank container or splash
    if (!_initialized) {
      return MaterialApp(
        theme: getAppTheme(brightness: currentBrightness),
        home: const Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }

    return MaterialApp.router(
      locale: _locale,
      supportedLocales: const [Locale('en'), Locale('hi')],
      title: 'Village Tracker',
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        AppLocalizations.delegate,
      ],
      theme: getAppTheme(brightness: currentBrightness),
      routerConfig: _router,
    );
  }
}
