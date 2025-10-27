import 'package:app_villagertracker/main.dart';
import 'package:flutter/material.dart';
import 'package:app_villagertracker/models/house.dart';
import 'package:provider/provider.dart';

class CustomListTileForHouses extends StatelessWidget {
  final House house;
  final VoidCallback onDelete;
  final VoidCallback onEdit;
  final String villageName; // for display (optional)
  final VoidCallback onTap;
  const CustomListTileForHouses({
    required this.house,
    required this.onDelete,
    required this.onEdit,
    required this.villageName,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final scale = size.width / 400; // base reference width ≈ 400px
    final accessLevel = context.watch<AccessLevelProvider>().accessLevel;
    return Card(
      elevation: 3,
      color: Theme.of(context).colorScheme.tertiaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onLongPress: () => _showActionMenu(context, accessLevel, scale),
        onTap: onTap,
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
                  title: Text('Edit House', style: textStyle),
                  onTap: onEdit,
                ),
                ListTile(
                  leading: Icon(
                    Icons.delete,
                    color: Colors.red,
                    size: iconSize,
                  ),
                  title: Text('Delete House', style: textStyle),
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
