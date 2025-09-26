import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

enum TileType { meetings, communityFacilities, families }

class Tile extends StatelessWidget {
  final TileType typeoftile;
  const Tile({required this.typeoftile, super.key});
  @override
  Widget build(BuildContext context) {
    String title;
    String route;
    AppLocalizations? localizations = AppLocalizations.of(context);

    switch (typeoftile) {
      case TileType.meetings:
        title = localizations?.meetings ?? "Meetings";
        route = '/meetings';
        break;
      case TileType.communityFacilities:
        title = localizations?.cfacilities ?? "Community Facilities";
        route = '/community_facilities';
        break;
      case TileType.families:
        title = localizations?.families ?? "Families";
        route = '/families';
        break;
    }

    return ElevatedButton(
      onPressed: () {
        Navigator.pushNamed(context, route);
      },
      child: Text(title, style: const TextStyle(fontSize: 16)),
    );
  }
}
