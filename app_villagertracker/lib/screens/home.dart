import 'package:app_villagertracker/components/heroes.dart';
import 'package:app_villagertracker/components/tile.dart';
import 'package:app_villagertracker/main.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class MyHomePage extends StatelessWidget {
  final String villageId;
  final String userId;
  final String villageName;
  const MyHomePage({
    required this.villageId,
    required this.userId,
    required this.villageName,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final int userStatus = context.watch<AccessLevelProvider>().accessLevel;

    final size = MediaQuery.of(context).size;
    final height = size.height;
    final width = size.width;

    // Responsive scale factor based on screen height
    final screenWidth = MediaQuery.of(context).size.width;
    final scale = (screenWidth / 400).clamp(0.8, 1.2);

    // Zones for heroes and buttons
    final topZone = height * 0.2;
    final bottomZone = height * 0.2;
    final middleZone = height - (topZone + bottomZone);

    return Scaffold(
      appBar: AppBar(title: Text(villageName)),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20 * scale),
        child: LayoutBuilder(
          builder: (context, constraints) => Stack(
            children: [
              Positioned(
                top: constraints.maxHeight * 0.1,
                left: 0,
                right: 0,
                child: LogoHero(
                  alpha: 0.4,
                  maxHeight: constraints.maxHeight * 0.2,
                ),
              ),
              Positioned(
                bottom: constraints.maxHeight * 0.1,
                left: 0,
                right: 0,
                child: LogoTextHero(
                  alpha: 0.4,
                  maxHeight: constraints.maxHeight * 0.2,
                ),
              ),
              Center(
                child: Column(
                  mainAxisSize:
                      MainAxisSize.min, // keeps the group vertically compact
                  crossAxisAlignment:
                      CrossAxisAlignment.stretch, // buttons take full width
                  children: [
                    for (var tile
                        in (userStatus == 4
                            ? TileType.values
                            : TileType.values.where(
                                (tile) => tile != TileType.getFeedback,
                              ))) ...[
                      Tile(
                        typeoftile: tile,
                        villageId: villageId,
                        userId: userId,
                      ),
                      SizedBox(
                        height: 8 * scale,
                      ), // vertical spacing between buttons
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
