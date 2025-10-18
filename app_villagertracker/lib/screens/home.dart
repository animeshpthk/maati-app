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
        child: LayoutBuilder(
          builder: (context, constraints) => Stack(
            children: [
              Positioned(
                top: constraints.maxHeight * 0.1,
                left: 0,
                right: 0,
                child: LogoHero(alpha: 0.4),
              ),
              Positioned(
                bottom: constraints.maxHeight * 0.1,
                left: 0,
                right: 0,
                child: LogoTextHero(alpha: 0.4),
              ),
              Positioned(
                top: constraints.maxHeight * 0.43,
                left: 0,
                right: 0,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 20,
                  children: TileType.values
                      .map(
                        (tile) => Tile(
                          typeoftile: tile,
                          villageId: villageId,
                          userId: userId,
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
