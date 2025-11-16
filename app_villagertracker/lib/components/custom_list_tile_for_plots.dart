import 'package:app_villagertracker/main.dart';
import 'package:app_villagertracker/models/building.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CustomListTileForPlots extends StatelessWidget {
  final Plot plot;
  final VoidCallback onDelete;
  final VoidCallback onEdit;
  final VoidCallback onTap;
  final String buildingName;

  const CustomListTileForPlots({
    required this.plot,
    required this.onDelete,
    required this.onEdit,
    required this.onTap,
    required this.buildingName,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final scaleW = MediaQuery.of(context).size.width / 400;
    final scaleH = MediaQuery.of(context).size.height / 800;
    final int accessLevel = context.watch<AccessLevelProvider>().accessLevel;

    void _showOptionsSheet() {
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
                    title: Text("Edit Plot", style: textStyle),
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
                    title: Text("Delete Plot", style: textStyle),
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
        onLongPress: accessLevel == 1 ? _showOptionsSheet : null,
        child: Padding(
          padding: EdgeInsets.all(16.0 * ((scaleW + scaleH) / 2)),
          child: Row(
            children: [
              // Main content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Plot name
                    Text(
                      plot.name,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 20 * scaleW,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 4 * scaleH),

                    // Building type
                    Text(
                      buildingName,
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

              // Status indicator
              if (plot.deleted) ...[
                Icon(Icons.archive, color: Colors.grey, size: 20 * scaleW),
                SizedBox(width: 8 * scaleW),
                Text(
                  "Archived",
                  style: TextStyle(
                    fontSize: 12 * scaleW,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
