import 'package:app_villagertracker/models/building.dart';
import 'package:flutter/material.dart';

class CustomListTileForBuildings extends StatelessWidget {
  final Building building;
  final VoidCallback onDelete;
  final VoidCallback onEdit;
  const CustomListTileForBuildings({
    required this.building,
    required this.onDelete,
    required this.onEdit,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Card(
          elevation: 3,
          color: Theme.of(
            context,
          ).colorScheme.tertiaryContainer, // restored background

          margin: EdgeInsets.all(12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Building Details",
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 12),

                _buildRow("Building Name:", building.name),
                _buildRow("Deleted:", building.deleted.toString()),
                _buildRow("Type ID:", building.typeId),
                _buildRow(
                  "Stages:",
                  (building.stages.isEmpty)
                      ? "No Stages"
                      : building.stages
                            .map((stage) => stage.stageId.toString())
                            .toString(),
                ),
                _buildRow("Type ID:", building.typeId),
                _buildRow("Village ID:", building.villageId.toString()),
              ],
            ),
          ),
        ),

        // Delete button in the top-right corner
        Positioned(
          right: 25,
          top: 25,
          child: GestureDetector(
            onTap: onDelete,
            child: Container(
              decoration: ShapeDecoration(
                color: Colors.redAccent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12), // squircle corners
                ),
              ),
              padding: EdgeInsets.all(8),
              child: Icon(Icons.delete, color: Colors.white, size: 20),
            ),
          ),
        ),
        Positioned(
          right: 25,
          bottom: 25,
          child: GestureDetector(
            onTap: onEdit,
            child: Container(
              decoration: ShapeDecoration(
                color: Colors.blueAccent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12), // squircle corners
                ),
              ),
              padding: EdgeInsets.all(8),
              child: Icon(Icons.edit, color: Colors.white, size: 20),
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
