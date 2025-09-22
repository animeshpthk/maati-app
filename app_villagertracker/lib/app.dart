import 'package:app_villagertracker/screens/add_meeting.dart';
import 'package:app_villagertracker/screens/login.dart';
import 'package:app_villagertracker/screens/meetings.dart';
import 'package:app_villagertracker/screens/welcome.dart';
import 'package:flutter/material.dart';
import 'package:app_villagertracker/screens/home.dart';

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Brightness currentbrightness = Brightness.light;
  void _toggleTheme() {
    setState(() {
      currentbrightness = currentbrightness == Brightness.light
          ? Brightness.dark
          : Brightness.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Village Tracker',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.lightGreen,
          brightness: currentbrightness,
        ),
      ),
      routes: {
        '/home': (context) => const MyHomePage(title: 'Home'),
        '/login': (context) => const LoginScreen(),
        '/welcome': (context) => WelcomeScreen(toggleTheme: _toggleTheme),
        '/meetings': (context) => MeetingScreen(heldBy: "officer123"),
        '/add_meeting': (context) =>
            AddMeetingScreen(villageId: "VILL001", heldBy: "officer123"),
      },

      initialRoute: '/welcome',
    );
  }
}
