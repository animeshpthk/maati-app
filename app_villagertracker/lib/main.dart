import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:app_villagertracker/app.dart';
import 'package:provider/provider.dart';
import 'package:device_preview/device_preview.dart';

void main() {
  runApp(
    DevicePreview(
      enabled: false, //!kReleaseMode,
      builder: (context) => ChangeNotifierProvider(
        create: (_) => AccessLevelProvider(),
        child: const MyApp(),
      ),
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
