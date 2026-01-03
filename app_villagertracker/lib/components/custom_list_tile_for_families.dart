import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:app_villagertracker/models/family.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class CustomListTileForFamilies extends StatefulWidget {
  final FamilySmall family;
  final String userId;
  final String villageId;
  final String optionName;

  const CustomListTileForFamilies({
    required this.family,
    required this.userId,
    required this.villageId,
    required this.optionName,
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
    final scaleW = MediaQuery.of(context).size.width / 400;
    final scaleH = MediaQuery.of(context).size.height / 800;
    final loc = AppLocalizations.of(context);

    Widget buildRow(String label, String value) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 2 * scaleH),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 1,
              child: Text(
                label,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 12 * scaleW,
                  color: Theme.of(context).colorScheme.onSurface.withAlpha(180),
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Text(
                value,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontSize: 12 * scaleW,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Card(
      elevation: 3,
      color: Theme.of(context).colorScheme.tertiaryContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12 * scaleW),
      ),
      margin: EdgeInsets.symmetric(
        horizontal: 20 * scaleW,
        vertical: 8 * scaleH,
      ),
      child: InkWell(
        onTap: () {
          context.push(
            '/families/${widget.villageId}/${widget.userId}/${widget.family.familyId}',
          );
        },
        borderRadius: BorderRadius.circular(12 * scaleW),
        child: Padding(
          padding: EdgeInsets.all(16 * scaleW),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Family Icon
              Container(
                width: 50 * scaleW,
                height: 50 * scaleW,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.family_restroom,
                  size: 24 * scaleW,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),

              SizedBox(width: 16 * scaleW),

              // Family Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header with Mukhiya Name
                    Text(
                      widget.family.mukhiyaName,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 16 * scaleW,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),

                    SizedBox(height: 8 * scaleH),

                    // Option Name
                    Text(
                      widget.optionName,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 12 * scaleW,
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withAlpha(150),
                        fontStyle: FontStyle.italic,
                      ),
                    ),

                    SizedBox(height: 12 * scaleH),

                    // Details in compact rows
                    buildRow(
                      "${loc?.familyId ?? "Family ID"}:",
                      widget.family.familyId,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
