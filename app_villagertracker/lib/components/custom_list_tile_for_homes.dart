import 'package:flutter/material.dart';
import 'package:app_villagertracker/models/house.dart';
import 'package:app_villagertracker/theme/theme.dart';

class CustomListTileForHomes extends StatelessWidget {
  final HomeDetail home;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  const CustomListTileForHomes({
    required this.home,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    Widget _buildRow(String label, String value) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 1,
              child: Text(label, style: Theme.of(context).textTheme.titleLarge),
            ),
            Expanded(
              flex: 3,
              child: Text(
                value.isNotEmpty ? value : "-",
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          ],
        ),
      );
    }

    return Card(
      elevation: 3,
      color: Theme.of(context).colorScheme.tertiaryContainer,
      margin: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(25.0, 25, 25, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Header Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  home.mukhiyaName,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                ),
                Text(
                  home.homeId.isNotEmpty ? "ID: ${home.homeId}" : "No ID",
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),
            _buildRow("Family ID:", home.familyId),
            _buildRow("Current Stage:", home.currentStage),
            _buildRow(
              "Stages Completed:",
              home.stagesCompleted.isNotEmpty
                  ? home.stagesCompleted.join(", ")
                  : "None",
            ),
            _buildRow(
              "Docs:",
              home.docs.isNotEmpty ? home.docs.join(", ") : "None",
            ),

            const SizedBox(height: 20),
            Divider(height: 10, color: Colors.white),
            const SizedBox(height: 5),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              spacing: 5,
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onDelete,
                    icon: const Icon(
                      Icons.delete,
                      color: Colors.white,
                      size: 20,
                    ),
                    style: context.buttons.delete,
                    label: const Text('Delete'),
                  ),
                ),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit, size: 20),
                    style: context.buttons.editButton,
                    label: const Text('Edit'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
