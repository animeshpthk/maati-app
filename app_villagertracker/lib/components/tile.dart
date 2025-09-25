import 'package:flutter/material.dart';

enum TileType { meetings, communityFacilities, families }

class Tile extends StatelessWidget {
  final TileType typeoftile;
  const Tile({required this.typeoftile, super.key});

  @override
  Widget build(BuildContext context) {
    String title = "";
    IconData icon = Icons.people;
    switch (typeoftile) {
      case TileType.meetings:
        title = "Meetings";
        icon = Icons.meeting_room;
      case TileType.communityFacilities:
        title = "Community Facilities";
        icon = Icons.account_balance;
      case TileType.families:
        title = "Families";
        icon = Icons.people;
    }
    return Expanded(
      child: Material(
        color: Theme.of(context).colorScheme.primaryContainer,
        child: InkWell(
          onTap: () {
            Navigator.pushNamed(
              context,
              typeoftile == TileType.communityFacilities
                  ? '/community_facilities'
                  : typeoftile == TileType.meetings
                  ? '/meetings'
                  : '/families',
            );
          },
          child: Container(
            padding: EdgeInsetsGeometry.all(35),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(
                  icon,
                  size: 250,
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.15),
                ),
                Align(
                  alignment: Alignment.bottomLeft,
                  child: Text(title, style: TextStyle(fontSize: 35)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
