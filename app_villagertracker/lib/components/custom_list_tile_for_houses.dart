import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:app_villagertracker/main.dart';
import 'package:flutter/material.dart';
import 'package:app_villagertracker/models/house.dart';
import 'package:provider/provider.dart';

class CustomListTileForHouses extends StatelessWidget {
  final House house;
  final VoidCallback onDelete;
  final VoidCallback onEdit;
  final VoidCallback onTap;

  const CustomListTileForHouses({
    required this.house,
    required this.onDelete,
    required this.onEdit,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final scaleW = MediaQuery.of(context).size.width / 400;
    final scaleH = MediaQuery.of(context).size.height / 800;
    final int accessLevel = context.watch<AccessLevelProvider>().accessLevel;
    final loc = AppLocalizations.of(context);
    void showOptionsSheet() {
      showModalBottomSheet(
        context: context,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(16 * scaleW),
          ),
        ),
        builder: (_) {
          final textStyle = TextStyle(fontSize: 16 * scaleW);
          final iconSize = 24 * scaleW;

          return SafeArea(
            child: Wrap(
              children: [
                if (accessLevel == 1) ...[
                  ListTile(
                    leading: Icon(
                      Icons.edit,
                      size: iconSize,
                      color: Colors.orangeAccent,
                    ),
                    title: Text("Edit House", style: textStyle),
                    onTap: () {
                      Navigator.pop(context);
                      onEdit();
                    },
                  ),
                  ListTile(
                    leading: Icon(
                      Icons.delete,
                      size: iconSize,
                      color: Colors.redAccent,
                    ),
                    title: Text("Delete House", style: textStyle),
                    onTap: () {
                      Navigator.pop(context);
                      onDelete();
                    },
                  ),
                  const Divider(),
                ],
                ListTile(
                  leading: Icon(Icons.close, size: iconSize),
                  title: Text("Cancel", style: textStyle),
                  onTap: () => Navigator.pop(context),
                ),
              ],
            ),
          );
        },
      );
    }

    return Card(
      elevation: 3,
      color: Theme.of(context).colorScheme.tertiaryContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12 * scaleW),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: accessLevel == 1 ? showOptionsSheet : null,
        child: Padding(
          padding: EdgeInsets.all(16.0 * ((scaleW + scaleH) / 2)),
          child: Row(
            children: [
              // Main content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Mukhiya name
                    Text(
                      house.mukhiyaName,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 20 * scaleW,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 4 * scaleH),

                    // Village name and home count
                    Text(
                      '${house.numberOfHome} ${loc?.homes ?? "Homes"}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withAlpha(150),
                        fontSize: 14 * scaleW,
                      ),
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
