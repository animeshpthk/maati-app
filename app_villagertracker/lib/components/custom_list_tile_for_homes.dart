import 'package:app_villagertracker/l10n/app_localizations.dart';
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
    final scaleW = MediaQuery.of(context).size.width / 400;
    final scaleH = MediaQuery.of(context).size.height / 800;
    final loc = AppLocalizations.of(context);
    return Card(
      elevation: 3,
      color: Theme.of(context).colorScheme.tertiaryContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12 * scaleW),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(16.0 * ((scaleW + scaleH) / 2)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Mukhiya Name
              Text(
                home.mukhiyaName,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 20 * scaleW,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: 4 * scaleH),

              // Home ID
              Text(
                home.familyId.isNotEmpty
                    ? "${loc?.id ?? "ID"}: ${home.familyId}"
                    : "No ID",
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withAlpha(150),
                  fontSize: 14 * scaleW,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
