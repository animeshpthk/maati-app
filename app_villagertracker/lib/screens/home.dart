import 'package:app_villagertracker/components/tile.dart';
import 'package:flutter/material.dart';

class MyHomePage extends StatelessWidget {
  final String title;
  const MyHomePage({required this.title, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      drawer: Drawer(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Tile(typeoftile: TileType.meetings),
          Tile(typeoftile: TileType.communityFacilities),
          Tile(typeoftile: TileType.families),
        ],
      ),
    );
  }
}
