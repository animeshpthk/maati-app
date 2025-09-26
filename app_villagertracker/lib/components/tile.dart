import 'package:flutter/material.dart';

enum TileType { meetings, communityFacilities, families }

class Tile extends StatelessWidget {
  final TileType typeoftile;
  const Tile({required this.typeoftile, super.key});

  @override
  Widget build(BuildContext context) {
    String title = "";
    IconData icon = Icons.family_restroom_outlined;
    switch (typeoftile) {
      case TileType.meetings:
        title = "Meetings";
        icon = Icons.event_note_outlined;
      case TileType.communityFacilities:
        title = "Community Facilities";
        icon = Icons.home_work_outlined;
      case TileType.families:
        title = "Families";
        icon = Icons.family_restroom_outlined;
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
          child: LayoutBuilder(
            builder: (context, constraints) {
              final iconSize = constraints.maxHeight * 0.65;
              final fontSize = constraints.maxHeight * 0.1;
              final textOffset = constraints.maxHeight * 0.05;

              return Padding(
                padding: EdgeInsets
                    .zero, //EdgeInsets.all(constraints.maxHeight * 0.05),
                child: Stack(
                  children: [
                    Center(
                      child: ShaderMask(
                        shaderCallback: (bounds) => LinearGradient(
                          colors: [
                            Theme.of(context).colorScheme.onPrimaryContainer
                                .withValues(alpha: 0.1),
                            Theme.of(context).colorScheme.onPrimaryContainer
                                .withValues(alpha: 0.05),
                          ],
                        ).createShader(bounds),
                        blendMode: BlendMode.srcIn,
                        child: Icon(icon, size: iconSize),
                      ),
                    ),
                    Positioned(
                      bottom: textOffset,
                      left: textOffset,
                      child: Text(title, style: TextStyle(fontSize: fontSize)),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
