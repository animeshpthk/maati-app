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
    final size = MediaQuery.of(context).size;
    final scaleW = size.width / 400; // baseline width
    final scaleH = size.height / 800; // baseline height

    Widget _buildRow(String label, String value) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 4 * scaleH),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Flexible(
              flex: 2,
              child: Text(
                label,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontSize: 16 * scaleW,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(width: 8 * scaleW),
            Flexible(
              flex: 3,
              child: Text(
                value.isNotEmpty ? value : "-",
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontSize: 16 * scaleW),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );
    }

    return Card(
      elevation: 3 * scaleH,
      color: Theme.of(context).colorScheme.tertiaryContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12 * scaleW),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            25 * scaleW,
            25 * scaleH,
            25 * scaleW,
            10 * scaleH,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      home.mukhiyaName,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 18 * scaleW,
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withValues(alpha: 0.5),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SizedBox(width: 8 * scaleW),
                  Flexible(
                    child: Text(
                      home.homeId.isNotEmpty ? "ID: ${home.homeId}" : "No ID",
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 16 * scaleW,
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withValues(alpha: 0.5),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 20 * scaleH),
              _buildRow("Family ID:", home.familyId),
              _buildRow("Current Stage:", home.currentStage),
              SizedBox(height: 20 * scaleH),

              FractionallySizedBox(
                widthFactor: 1,
                child: ElevatedButton.icon(
                  onPressed: home.docs.isEmpty ? null : () {},
                  icon: Icon(Icons.link, size: 20 * scaleW),
                  label: Text(
                    home.docs.isEmpty ? "No Docs" : "View Docs",
                    style: TextStyle(fontSize: 16 * scaleW),
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(
                      vertical: 12 * scaleH,
                      horizontal: 16 * scaleW,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
