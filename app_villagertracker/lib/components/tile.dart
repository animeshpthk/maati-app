import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

enum TileType {
  meetings,
  houses,
  houseMaterials,
  communityFacilities,
  communityFacilitiesMaterials,
  facilities,
  families,
  getFeedback,
}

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
    final localizations = AppLocalizations.of(context);

    switch (typeoftile) {
      case TileType.meetings:
        title = localizations?.meetings ?? "Meetings";
        route = '/meetings';
        break;
      case TileType.houses:
        title = localizations?.houses ?? "Houses";
        route = '/houses';
        break;
      case TileType.houseMaterials:
        title = localizations?.houseMaterials ?? "House Materials";
        route = "/materials/houses";
        break;
      case TileType.communityFacilities:
        title = localizations?.communityFacilities ?? "Community Facilities";
        route = '/community_facilities';
        break;
      case TileType.communityFacilitiesMaterials:
        title =
            localizations?.communityFacilityMaterials ??
            "Community Facility Materials";
        route = "/materials/community_facilities";
        break;
      case TileType.facilities:
        title = localizations?.verifyFacilities ?? 'Verify Facilities';
        route = '/facilities';
        break;
      case TileType.families:
        title = localizations?.families ?? "Families";
        route = '/families';
        break;
      case TileType.getFeedback:
        title = localizations?.viewFeedbacks ?? "View Feedbacks";
        route = "/view_feedbacks";
        break;
    }

    final screenWidth = MediaQuery.of(context).size.width;
    final scale = (screenWidth / 400).clamp(0.8, 1.2);

    return ElevatedButton(
      onPressed: () {
        context.push('$route/$villageId/$userId');
      },
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.symmetric(vertical: 14 * scale),
        textStyle: TextStyle(fontSize: 16 * scale, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12 * scale),
        ),
      ),
      child: Text(title, textAlign: TextAlign.center),
    );
  }
}
