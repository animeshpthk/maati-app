import 'package:app_villagertracker/components/custom_list_tile_for_homes.dart';
import 'package:flutter/material.dart';
import 'package:app_villagertracker/models/house.dart';
import 'package:app_villagertracker/theme/theme.dart';

class CustomListTileForHouses extends StatelessWidget {
  final House house;
  final VoidCallback onDelete;
  final VoidCallback onEdit;
  final String villageName; // for display (optional)
  const CustomListTileForHouses({
    required this.house,
    required this.onDelete,
    required this.onEdit,
    required this.villageName,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      color: Theme.of(context).colorScheme.tertiaryContainer,
      // margin: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onLongPress: () {
          _showEditOrDeleteMenu(context);
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(25.0, 25, 25, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Header row (Mukhiya and status)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    house.mukhiyaName,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                  Text(
                    "${house.numberOfHome} Homes",
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
              // Action row
            ],
          ),
        ),
      ),
    );
  }

  void _showEditOrDeleteMenu(BuildContext context) {
    showAdaptiveDialog(
      context: context,
      builder: (context) {
        return SimpleDialog(
          title: Text('Options'),
          children: [
            SimpleDialogOption(onPressed: onEdit, child: const Text("Edit")),
            SimpleDialogOption(
              onPressed: onDelete,
              child: const Text("Delete"),
            ),
          ],
        );
      },
    );
  }
}
