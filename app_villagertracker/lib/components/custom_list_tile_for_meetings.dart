import 'package:app_villagertracker/models/meeting.dart';
import 'package:app_villagertracker/theme/theme.dart';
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
    Widget _buildRow(String label, String value) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 1,
              child: Text(label, style: Theme.of(context).textTheme.titleLarge),
            ),
            Expanded(
              flex: 3,
              child: Text(style: Theme.of(context).textTheme.titleLarge, value),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Card(
          elevation: 3,
          color: Theme.of(
            context,
          ).colorScheme.tertiaryContainer, // restored background

          margin: EdgeInsets.symmetric(horizontal: 30, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(25.0, 25, 25, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      meeting.heldBy,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withValues(alpha: 0.5),
                      ),
                    ),
                    Text(
                      meeting.time.difference(DateTime.now()).inDays > 0
                          ? "In ${meeting.time.difference(DateTime.now()).inDays.toString()} days"
                          : meeting.time.difference(DateTime.now()).inDays == 0
                          ? meeting.time.difference(DateTime.now()).inHours >= 0
                                ? "In ${meeting.time.difference(DateTime.now()).inHours.toString()} hours"
                                : "${-meeting.time.difference(DateTime.now()).inHours} hours ago"
                          : "${-meeting.time.difference(DateTime.now()).inDays} days ago",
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
                Text(
                  meeting.notes ?? "No Notes",
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.displaySmall,
                ),
                SizedBox(height: 20),
                _buildRow("Venue:", meeting.venue),
                _buildRow("Attendees:", meeting.attendees.join(", ")),
                SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        iconAlignment: IconAlignment.start,
                        icon: Icon(Icons.link),
                        onPressed: () {},
                        label: Text(
                          "Docs",
                          style: TextStyle(fontWeight: FontWeight.bold),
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
                    (SizedBox(width: 40)),
                    Expanded(
                      child: ElevatedButton.icon(
                        iconAlignment: IconAlignment.start,
                        onPressed: () {},
                        label: Text("Photos"),
                        icon: Icon(
                          Icons.image,
                          color: Theme.of(
                            context,
                          ).colorScheme.onTertiaryFixed.withValues(alpha: 0.65),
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
                SizedBox(height: 20),
                Divider(height: 10, color: Colors.white),
                SizedBox(height: 5),
                if (heldBy == meeting.heldBy) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    spacing: 5,
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: onDelete,
                          icon: Icon(
                            Icons.delete,
                            color: Colors.white,
                            size: 20,
                          ),
                          style: context.buttons.delete,
                          label: Text('Delete'),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          meeting.time.toString().substring(0, 16),
                          style: TextStyle(letterSpacing: 2),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: onEdit,
                          icon: Icon(Icons.edit, size: 20),
                          style: context.buttons.editButton,
                          label: Text('Edit'),
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  Text(
                    meeting.time.toString().substring(0, 16),
                    style: TextStyle(letterSpacing: 2),
                  ),
                ],
              ],
            ),
          ),
        ),

        // Delete button in the top-right corner
      ],
    );
  }
}
