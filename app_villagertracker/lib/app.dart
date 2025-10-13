import 'package:app_villagertracker/components/auth_guard.dart';
import 'package:app_villagertracker/main.dart';
import 'package:app_villagertracker/models/building.dart';
import 'package:app_villagertracker/models/family.dart';
import 'package:app_villagertracker/models/family_update.dart';
import 'package:app_villagertracker/models/member_update.dart';
import 'package:app_villagertracker/models/user.dart';
import 'package:app_villagertracker/models/feedback.dart' as fb;
import 'package:app_villagertracker/screens/add_feedback.dart';
import 'package:app_villagertracker/screens/add_meeting.dart';
import 'package:app_villagertracker/screens/add_plot.dart';
import 'package:app_villagertracker/screens/community_facilities.dart';
import 'package:app_villagertracker/screens/edit_family.dart';
import 'package:app_villagertracker/screens/edit_family_member.dart';
import 'package:app_villagertracker/screens/edit_plot.dart';
import 'package:app_villagertracker/screens/families.dart';
import 'package:app_villagertracker/screens/family_details.dart';
import 'package:app_villagertracker/screens/feedback_detail.dart';
import 'package:app_villagertracker/screens/home.dart';
import 'package:app_villagertracker/screens/login.dart';
import 'package:app_villagertracker/screens/meetings.dart';
import 'package:app_villagertracker/screens/member_details.dart';
import 'package:app_villagertracker/screens/plot_detail.dart';
import 'package:app_villagertracker/screens/select_villager.dart';
import 'package:app_villagertracker/screens/signup.dart';
import 'package:app_villagertracker/screens/update_family_member_update.dart';
import 'package:app_villagertracker/screens/update_family_update.dart';
import 'package:app_villagertracker/screens/verify_family_updates.dart';
import 'package:app_villagertracker/screens/verify_member_updates.dart';
import 'package:app_villagertracker/screens/view_feedbacks.dart';
import 'package:app_villagertracker/screens/welcome.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:app_villagertracker/services/app_preferences.dart';
import 'package:app_villagertracker/services/secure_storage.dart';
import 'package:app_villagertracker/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Brightness currentBrightness = Brightness.light;
  Locale _locale = const Locale('en');

  AppLogger logger = AppLogger();
  late Future<void> _initialized;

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
    final isValidToken = await SingletonApiClient.checkTokenValid();
    if (!isValidToken) AuthStorage.instance.clearAll();
    final token = await AuthStorage.instance.getAccessToken();
    final initialLocation = (token != null && token.isNotEmpty && isValidToken)
        ? '/home'
        : '/welcome';

    final user = await AuthStorage.instance.getUser();
    final accessLevel = user?.role.status ?? 1;
    if (mounted) {
      context.read<AccessLevelProvider>().setAccessLevel(accessLevel);
    }
    _router = GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(
          path: '/home',
          pageBuilder: (context, state) => MaterialPage(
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
            child: FutureBuilder<User?>(
              future: AuthStorage.instance.getUser(),
              builder: (ctx, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return Scaffold(
                    appBar: AppBar(title: Text("Loading")),
                    body: Center(child: CircularProgressIndicator()),
                  );
                }
                final user = snapshot.data;
                return AuthGuard(
                  child: MyHomePage(
                    villageId: state.pathParameters['villageId']!,
                    userId: user!.userId,
                  ),
                );
              },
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
          builder: (context, state) =>
              LoginScreen(reason: state.uri.queryParameters['reason']),
        ),
        GoRoute(
          path: '/welcome/signup',
          builder: (context, state) => SignupScreen(),
        ),

        GoRoute(
          path: '/meetings/:villageId/:userId',
          pageBuilder: (context, state) => MaterialPage(
            child: AuthGuard(
              child: MeetingScreen(
                heldBy: state.pathParameters["userId"]!,
                villageId: state.pathParameters["villageId"]!,
              ),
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
          builder: (context, state) => AuthGuard(
            child: CommunityFacilitiesScreen(
              villageId: state.pathParameters["villageId"]!,
            ),
          ),
        ),
        GoRoute(
          path: '/community_facilities/plot_view/:villageId/:userId',
          builder: (c, s) => AuthGuard(
            child: PlotDetailsScreen(
              userId: s.pathParameters['userId']!,
              villageId: s.pathParameters['villageId']!,
              plot: s.extra as Plot,
            ),
          ),
        ),
        GoRoute(
          path: '/add_plot/:villageId/:userId',
          builder: (context, state) => AuthGuard(
            child: AddPlotScreen(villageId: state.pathParameters["villageId"]!),
          ),
        ),
        GoRoute(
          path: '/edit_plot/:villageId/:userId',
          builder: (context, state) =>
              AuthGuard(child: EditPlotScreen(plot: state.extra as Plot)),
        ),
        GoRoute(
          path: '/families/:villageId/:userId',
          builder: (context, state) => AuthGuard(
            child: FamilyScreen(
              villageId: state.pathParameters["villageId"]!,
              userId: state.pathParameters["userId"]!,
            ),
          ),
        ),
        GoRoute(
          path: '/families/:villageId/:userId/:familyId',
          builder: (context, state) => AuthGuard(
            child: FamilyDetailsScreen(
              villageId: state.pathParameters["villageId"]!,
              userId: state.pathParameters["userId"]!,
              familyId: state.pathParameters["familyId"]!,
            ),
          ),
        ),
        GoRoute(
          path: '/families/:villageId/:userId/:familyId/:memberId',
          builder: (context, state) => AuthGuard(
            child: MemberDetailsScreen(
              villageId: state.pathParameters["villageId"]!,
              userId: state.pathParameters["userId"]!,
              familyId: state.pathParameters["familyId"]!,
              member: state.extra as Member,
            ),
          ),
        ),
        GoRoute(
          path: '/family_update_member/:villageId/:userId/:familyId',
          builder: (context, state) => AuthGuard(
            child: EditFamilyMemberScreen(
              userId: state.pathParameters["userId"]!,
              familyId: state.pathParameters["familyId"]!,
              member: state.extra as Member,
            ),
          ),
        ),
        GoRoute(
          path: '/family_update_family/:villageId/:userId/:familyId',
          builder: (context, state) => AuthGuard(
            child: EditFamilyScreen(
              family: state.extra as Family,
              userId: state.pathParameters['userId']!,
            ),
          ),
        ),
        GoRoute(
          path: '/view_updates_family/:villageId/:userId/:familyId',
          builder: (context, state) => AuthGuard(
            child: VerifyFamilyUpdateScreen(
              familyId: state.pathParameters['familyId']!,
              userId: state.pathParameters['userId']!,
              family: state.extra as Family,
            ),
          ),
        ),
        GoRoute(
          path: '/view_updates_member/:villageId/:userId/:familyId',
          builder: (context, state) => AuthGuard(
            child: VerifyMemberUpdateScreen(
              familyId: state.pathParameters['familyId']!,
              userId: state.pathParameters['userId']!,
              member: state.extra as Member,
            ),
          ),
        ),
        GoRoute(
          path: '/update_family_update/:villageId/:userId/:familyId',
          builder: (c, s) => AuthGuard(
            child: UpdateFamilyUpdateScreen(
              userId: s.pathParameters['userId']!,
              update: s.extra as FamilyUpdate,
              familyId: s.pathParameters['familyId']!,
            ),
          ),
        ),
        GoRoute(
          path:
              '/update_member_update/:villageId/:userId/:familyId/:nameUpdate',
          builder: (c, s) => AuthGuard(
            child: UpdateMemberUpdateScreen(
              nameUpdate: s.pathParameters['nameUpdate']!,
              userId: s.pathParameters['userId']!,
              update: s.extra as MemberUpdate,
              familyId: s.pathParameters['familyId']!,
            ),
          ),
        ),
        GoRoute(
          path: '/add_family_update/:villageId/:userId/:familyId',
          builder: (c, s) => AuthGuard(
            child: EditFamilyScreen(
              userId: s.pathParameters['userId']!,
              family: s.extra as Family,
            ),
          ),
        ),
        GoRoute(
          path: '/add_member_update/:villageId/:userId/:familyId',
          builder: (c, s) => AuthGuard(
            child: EditFamilyMemberScreen(
              userId: s.pathParameters['userId']!,
              familyId: s.pathParameters['familyId']!,
              member: s.extra as Member,
            ),
          ),
        ),
        GoRoute(path: '/add_feedback', builder: (c, s) => AddFeedbackScreen()),
        GoRoute(
          path: '/view_feedbacks/:villageId/:userId',
          builder: (c, s) => AuthGuard(
            child: ViewFeedbackScreen(
              villageId: s.pathParameters['villageId']!,
            ),
          ),
        ),
        GoRoute(
          path: '/feedback_details/:id',
          builder: (c, s) => AuthGuard(
            child: FeedbackDetailsScreen(feedbackId: s.pathParameters['id']!),
          ),
        ),
      ],
    );
  }

  @override
  void initState() {
    super.initState();
    _initialized = _loadApp();
  }

  Future<void> _loadApp() async {
    await _loadPreferences();
    await _checkAuth();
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
    return FutureBuilder(
      future: _initialized,
      builder: (ctx, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return MaterialApp(
            theme: getAppTheme(brightness: currentBrightness),
            home: const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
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
      },
    );
  }
}
