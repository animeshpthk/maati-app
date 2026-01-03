import 'package:app_villagertracker/components/docs_photos_preview.dart';
import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:app_villagertracker/models/meeting.dart';
import 'package:flutter/material.dart';

class CustomListTileForMeetings extends StatelessWidget {
  final Meeting meeting;
  final VoidCallback onDelete;
  final VoidCallback onEdit;
  final String heldBy;
  const CustomListTileForMeetings({
    required this.meeting,
    required this.onDelete,
    required this.onEdit,
    required this.heldBy,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final scaleW = MediaQuery.of(context).size.width / 400;
    final scaleH = MediaQuery.of(context).size.height / 800;
    final loc = AppLocalizations.of(context);

    Widget buildRow(String label, String value) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 4 * scaleH),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 1,
              child: Text(
                label,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontSize: 14 * scaleW),
              ),
            ),
            Expanded(
              flex: 3,
              child: Text(
                value,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontSize: 14 * scaleW),
              ),
            ),
          ],
        ),
      );
    }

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
                ListTile(
                  leading: Icon(
                    Icons.edit,
                    size: iconSize,
                    color: Colors.orangeAccent,
                  ),
                  title: Text(
                    "${loc?.edit ?? "Edit"} ${loc?.meetings ?? "Meeting"}",
                    style: textStyle,
                  ),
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
                  title: Text(
                    "${loc?.delete ?? "Delete"} ${loc?.meetings ?? "Meeting"}",
                    style: textStyle,
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    onDelete();
                  },
                ),
                const Divider(),
                ListTile(
                  leading: Icon(Icons.close, size: iconSize),
                  title: Text(loc?.cancel ?? "Cancel", style: textStyle),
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
      margin: EdgeInsets.symmetric(
        horizontal: 20 * scaleW,
        vertical: 10 * scaleH,
      ),
      child: InkWell(
        onTap: null, // No tap action
        onLongPress: heldBy == meeting.heldBy
            ? showOptionsSheet
            : null, // Long press
        borderRadius: BorderRadius.circular(12 * scaleW),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20 * scaleW,
            20 * scaleH,
            20 * scaleW,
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
                      meeting.heldBy,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 16 * scaleW,
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withAlpha(180),
                      ),
                    ),
                  ),
                  Flexible(
                    child: Text(
                      meeting.time.difference(DateTime.now()).inDays > 0
                          ? "In ${meeting.time.difference(DateTime.now()).inDays} days"
                          : meeting.time.difference(DateTime.now()).inHours >= 0
                          ? "In ${meeting.time.difference(DateTime.now()).inHours} hours"
                          : meeting.time.difference(DateTime.now()).inDays < 0
                          ? "${-meeting.time.difference(DateTime.now()).inDays} ${loc?.daysAgo ?? "days ago"}"
                          : "${-meeting.time.difference(DateTime.now()).inHours} ${loc?.hoursAgo ?? "hours ago"}",
                      textAlign: TextAlign.end,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 14 * scaleW,
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withAlpha(150),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16 * scaleH),
              Text(
                meeting.notes ?? "No Notes",
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(fontSize: 14 * scaleW),
              ),
              SizedBox(height: 16 * scaleH),
              buildRow("${loc?.id ?? "ID"}:", meeting.meetingId ?? ""),
              buildRow("${loc?.venue ?? "Venue"}:", meeting.venue),
              buildRow(
                "${loc?.attendees ?? "Attendees"}:",
                meeting.attendees.join(", "),
              ),
              SizedBox(height: 16 * scaleH),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      iconAlignment: IconAlignment.start,
                      icon: Icon(Icons.link, size: 18 * scaleW),
                      onPressed: () {
                        showModalBottomSheet(
                          context: context,
                          builder: (context) => DocumentPreviewBottomSheet(
                            showPhotos: false,
                            urls: meeting.docs ?? [],
                          ),
                        );
                      },
                      label: Text(
                        loc?.documents ?? "Documents",
                        style: TextStyle(fontSize: 14 * scaleW),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(
                          context,
                        ).colorScheme.tertiaryFixedDim,
                        foregroundColor: Theme.of(
                          context,
                        ).colorScheme.onTertiaryFixed,
                      ),
                    ),
                  ),
                  SizedBox(width: 10 * scaleW),
                  Expanded(
                    child: ElevatedButton.icon(
                      iconAlignment: IconAlignment.start,
                      onPressed: () {
                        showModalBottomSheet(
                          context: context,
                          builder: (context) => DocumentPreviewBottomSheet(
                            showPhotos: true,
                            urls: meeting.photos ?? [],
                          ),
                        );
                      },
                      label: Text(
                        loc?.photos ?? "Photos",
                        style: TextStyle(fontSize: 14 * scaleW),
                      ),
                      icon: Icon(
                        Icons.image,
                        color: Theme.of(
                          context,
                        ).colorScheme.onTertiaryFixed.withAlpha(165),
                        size: 18 * scaleW,
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(
                          context,
                        ).colorScheme.tertiaryFixedDim,
                        foregroundColor: Theme.of(
                          context,
                        ).colorScheme.onTertiaryFixed,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    // Inside the class
  }
}
