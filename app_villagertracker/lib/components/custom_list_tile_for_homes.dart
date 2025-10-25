import 'package:flutter/material.dart';
import 'package:app_villagertracker/models/house.dart';

class CustomListTileForHomes extends StatelessWidget {
  final HomeDetail home;
  final VoidCallback onTap;
  const CustomListTileForHomes({
    required this.home,
    required this.onTap,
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(25.0, 25, 25, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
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
              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: home.docs.isEmpty ? null : () {},
                label: Text(home.docs.isEmpty ? "No Docs" : "View Docs"),
                icon: Icon(Icons.link),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
