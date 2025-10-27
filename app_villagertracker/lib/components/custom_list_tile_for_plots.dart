import 'package:app_villagertracker/main.dart';
import 'package:app_villagertracker/models/building.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CustomListTileForPlots extends StatelessWidget {
  final Plot plot;
  final VoidCallback onDelete;
  final VoidCallback onEdit;
  final VoidCallback onTap;

  const CustomListTileForPlots({
    required this.plot,
    required this.onDelete,
    required this.onEdit,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final scaleW = size.width / 400; // base width
    final scaleH = size.height / 800; // base height
    final int accessLevel = context.watch<AccessLevelProvider>().accessLevel;

    return Column(
      children: [
        Card(
          elevation: 3,
          color: Theme.of(context).colorScheme.tertiaryContainer,
          margin: EdgeInsets.symmetric(vertical: 12 * scaleH, horizontal: 0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12 * scaleW),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onLongPress: () => _showActionMenu(context, accessLevel, scaleW),
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.all(16.0 * ((scaleW + scaleH) / 2)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Responsive plot name
                  Center(
                    child: SizedBox(
                      width: size.width * 0.8, // max width
                      child: Text(
                        plot.name,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 20 * scaleW, // dynamically scaled
                        ),
                        textAlign: TextAlign.center,
                      ),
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

  void _showActionMenu(BuildContext context, int accessLevel, double scale) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        final textStyle = TextStyle(fontSize: 16 * scale.clamp(0.9, 1.2));
        final iconSize = 24 * scale.clamp(0.9, 1.3);

        return SafeArea(
          child: Wrap(
            children: [
              if (accessLevel == 1) ...[
                ListTile(
                  leading: Icon(
                    Icons.edit,
                    color: Colors.orange,
                    size: iconSize,
                  ),
                  title: Text('Edit Plot', style: textStyle),
                  onTap: onEdit,
                ),
                ListTile(
                  leading: Icon(
                    Icons.delete,
                    color: Colors.red,
                    size: iconSize,
                  ),
                  title: Text('Delete Plot', style: textStyle),
                  onTap: onDelete,
                ),
                const Divider(),
              ],
              ListTile(
                leading: Icon(Icons.close, size: iconSize),
                title: Text('Cancel', style: textStyle),
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      },
    );
  }
}
