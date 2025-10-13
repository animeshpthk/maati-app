import 'package:app_villagertracker/models/building.dart';
import 'package:flutter/material.dart';

class CustomListTileForBuildings extends StatelessWidget {
  final Building building;
  const CustomListTileForBuildings({required this.building, super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Card(
          elevation: 3,
          color: Theme.of(
            context,
          ).colorScheme.tertiaryContainer, // restored background

          margin: EdgeInsets.symmetric(horizontal: 0, vertical: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 40.0,
              horizontal: 16.0,
            ),
            child: Center(
              child: Text(
                building.name,
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

Widget _buildRow(String label, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4.0),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(label, style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        Expanded(flex: 3, child: Text(value)),
      ],
    ),
  );
}
