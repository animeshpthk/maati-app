import 'package:app_villagertracker/models/family.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class CustomListTileForFamilies extends StatefulWidget {
  final FamilySmall family;
  final String userId;
  final String villageId;

  const CustomListTileForFamilies({
    required this.family,
    required this.userId,
    required this.villageId,
    super.key,
  });

  @override
  State<CustomListTileForFamilies> createState() =>
      _CustomListTileForFamiliesState();
}

class _CustomListTileForFamiliesState extends State<CustomListTileForFamilies> {
  bool expanded = false;
  late Family fullFamily;
  bool isLoading = true;
  bool isError = false;
  AppLogger logger = AppLogger();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Card(
          elevation: 3,
          color: Theme.of(context).colorScheme.tertiaryContainer,
          margin: const EdgeInsets.only(left: 20, right: 20, top: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: InkWell(
            onTap: () {
              context.push(
                '/families/${widget.villageId}/${widget.userId}/${widget.family.familyId}',
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          children: [Icon(Icons.person, size: 100)],
                        ),
                      ),
                      Expanded(child: Spacer()),
                      Expanded(
                        flex: 4,
                        child: Column(
                          children: [
                            // Always visible rows
                            _buildRow(
                              "Mukhiya Name:",
                              widget.family.mukhiyaName.toString(),
                            ),
                            _buildRow(
                              "Relocation Option:",
                              widget.family.relocationOption.toString(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Expandable section
                ],
              ),
            ),
          ),
        ),

        // Action buttons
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
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(flex: 3, child: Text(value)),
      ],
    ),
  );
}
