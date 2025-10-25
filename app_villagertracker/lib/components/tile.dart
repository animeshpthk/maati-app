import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

enum TileType { meetings, houses, communityFacilities, families, getFeedback }

class Tile extends StatelessWidget {
  final TileType typeoftile;
  final String villageId;
  final String userId;
  const Tile({
    required this.typeoftile,
    required this.villageId,
    required this.userId,
    super.key,
  });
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
      case TileType.houses:
        title = "Houses";
        route = '/houses';
        break;
      case TileType.communityFacilities:
        title = localizations?.cfacilities ?? "Community Facilities";
        route = '/community_facilities';
        break;
      case TileType.families:
        title = localizations?.families ?? "Families";
        route = '/families';
        break;
      case TileType.getFeedback:
        title = "Get Feedback";
        route = "/view_feedbacks";
    }

    return ElevatedButton(
      onPressed: () {
        context.push('$route/$villageId/$userId');
      },
      child: Text(title, style: const TextStyle(fontSize: 16)),
    );
  }
}
