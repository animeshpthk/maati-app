import 'package:app_villagertracker/components/home_drawer.dart';
import 'package:app_villagertracker/components/tile.dart';
import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class MyHomePage extends StatelessWidget {
  final VoidCallback? toggleTheme;
  final VoidCallback? toggleLocale;
  const MyHomePage({this.toggleTheme, this.toggleLocale, super.key});

  @override
  Widget build(BuildContext context) {
    AppLocalizations? localizations = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(localizations?.home ?? "Home")),
      drawer: ProfileDrawer(
        toggleTheme: toggleTheme,
        toggleLocale: toggleLocale,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 40,
          children: [
            Tile(typeoftile: TileType.meetings),
            Tile(typeoftile: TileType.communityFacilities),
            Tile(typeoftile: TileType.families),
          ],
        ),
      ),
    );
  }
}
