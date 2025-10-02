import 'package:flutter/material.dart';
import 'package:app_villagertracker/app.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => AccessLevelProvider(),
      child: const MyApp(),
    ),
  );
}

class AccessLevelProvider extends ChangeNotifier {
  int _accessLevel = 0; // default value

  int get accessLevel => _accessLevel;

  void setAccessLevel(int level) {
    _accessLevel = level;
    notifyListeners();
  }
}
