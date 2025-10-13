import 'package:app_villagertracker/components/heroes.dart';
import 'package:app_villagertracker/components/tile.dart';
import 'package:flutter/material.dart';

class MyHomePage extends StatelessWidget {
  final String villageId;
  final String userId;
  const MyHomePage({required this.villageId, required this.userId, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(villageId)),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: Stack(
          children: [
            Positioned(top: 80, left: 20, child: LogoHero(alpha: 0.4)),
            Positioned(bottom: 80, left: 190, child: LogoTextHero(alpha: 0.4)),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 20,
              children: [
                Tile(
                  typeoftile: TileType.meetings,
                  villageId: villageId,
                  userId: userId,
                ),
                Tile(
                  typeoftile: TileType.communityFacilities,
                  villageId: villageId,
                  userId: userId,
                ),
                Tile(
                  typeoftile: TileType.families,
                  villageId: villageId,
                  userId: userId,
                ),
                Tile(
                  typeoftile: TileType.getFeedback,
                  villageId: villageId,
                  userId: userId,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
