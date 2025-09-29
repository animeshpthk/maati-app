import 'package:app_villagertracker/screens/add_meeting.dart';
import 'package:app_villagertracker/screens/add_plot.dart';
import 'package:app_villagertracker/screens/community_facilities.dart';
import 'package:app_villagertracker/screens/families.dart';
import 'package:app_villagertracker/screens/login.dart';
import 'package:app_villagertracker/screens/meetings.dart';
import 'package:app_villagertracker/screens/welcome.dart';
import 'package:app_villagertracker/services/app_preferences.dart';
import 'package:app_villagertracker/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:app_villagertracker/screens/home.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:app_villagertracker/services/logger.dart';

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Brightness currentbrightness = Brightness.light;
  Locale _locale = const Locale('en');
  AppLogger logger = AppLogger();
  void _toggleTheme() async {
    bool dark = currentbrightness == Brightness.dark;
    setState(() {
      currentbrightness = currentbrightness == Brightness.light
          ? Brightness.dark
          : Brightness.light;
    });
    logger.i(currentbrightness);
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

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    try {
      final dark = await AppPreferences.loadDarkMode();
      final localeCode = await AppPreferences.loadLocale();

      setState(() {
        currentbrightness = dark ? Brightness.dark : Brightness.light;
        _locale = Locale(localeCode);
      });
    } catch (e) {
      // If SharedPreferences fails, fallback to defaults
      setState(() {
        currentbrightness = Brightness.light;
        _locale = const Locale('en');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: _locale,
      supportedLocales: const [Locale('en'), Locale('hi')],
      title: 'Village Tracker',
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        AppLocalizations.delegate,
      ],
      theme: getAppTheme(brightness: currentbrightness),
      routes: {
        '/home': (context) =>
            MyHomePage(toggleTheme: _toggleTheme, toggleLocale: _toggleLocale),
        '/login': (context) => const LoginScreen(),
        '/welcome': (context) => WelcomeScreen(
          toggleTheme: _toggleTheme,
          toggleLocale: _toggleLocale,
        ),
        '/meetings': (context) => MeetingScreen(heldBy: "officer123"),
        '/add_meeting': (context) =>
            AddMeetingScreen(villageId: "VILL001", heldBy: "officer123"),
        '/community_facilities': (context) =>
            CommunityFacilitiesScreen(villageId: "VILL001"),
        '/add_plot': (context) => AddPlotScreen(villageId: "VILL001"),
        '/families': (context) => FamilyScreen(villageId: "V001"),
      },

      initialRoute: '/welcome',
    );
  }
}
