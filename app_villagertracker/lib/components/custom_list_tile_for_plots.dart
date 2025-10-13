import 'package:app_villagertracker/models/building.dart';
import 'package:flutter/material.dart';

class CustomListTileForPlots extends StatelessWidget {
  final Plot plot;
  final VoidCallback onDelete;
  final VoidCallback onEdit;
  final VoidCallback onVerify;
  final VoidCallback onTap;
  const CustomListTileForPlots({
    required this.plot,
    required this.onDelete,
    required this.onEdit,
    required this.onVerify,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Card(
          elevation: 3,
          color: Theme.of(
            context,
          ).colorScheme.tertiaryContainer, // restored background

          margin: EdgeInsets.symmetric(vertical: 12, horizontal: 0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        plot.name,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                  SizedBox(height: 12),

                  _buildRow("Village ID:", plot.villageId.toString()),
                  SizedBox(height: 20),
                  Divider(height: 10, color: Colors.white),
                  SizedBox(height: 5),
                  Center(
                    child: Text(
                      plot.familyId.toString().isEmpty
                          ? "NOT ASSIGNED"
                          : "ASSIGNED",
                      style: TextStyle(letterSpacing: 2),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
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
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          flex: 1,
          child: Text(label, style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        Expanded(flex: 7, child: Text(value, textAlign: TextAlign.right)),
      ],
    ),
  );
}
