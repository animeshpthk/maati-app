import 'package:app_villagertracker/screens/login.dart';
import 'package:flutter/material.dart';
import 'package:app_villagertracker/screens/home.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Village Tracker',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.lightGreen),
      ),
      routes: {
        '/home': (context) => const MyHomePage(title: 'Home'),
        '/login': (context) => const LoginScreen(),
      },

      initialRoute: '/login',
    );
  }
}
