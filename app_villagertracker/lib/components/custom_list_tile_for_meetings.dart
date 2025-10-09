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
    return Column(
      children: [
        Card(
          elevation: 3,
          color: Theme.of(
            context,
          ).colorScheme.tertiaryContainer, // restored background

          margin: EdgeInsets.all(12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meeting.time.difference(DateTime.now()).inDays > 0
                      ? "In ${meeting.time.difference(DateTime.now()).inDays.toString()} days"
                      : meeting.time.difference(DateTime.now()).inDays == 0
                      ? meeting.time.difference(DateTime.now()).inHours >= 0
                            ? "In ${meeting.time.difference(DateTime.now()).inHours.toString()} hours"
                            : "${-meeting.time.difference(DateTime.now()).inHours} hours ago"
                      : "${-meeting.time.difference(DateTime.now()).inDays} days ago",
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 12),

                _buildRow("Attendees:", meeting.attendees.join(", ")),
                _buildRow(
                  "Documents:",
                  meeting.docs?.join(", ") ?? "No Documents",
                ),
                _buildRow("Held By:", meeting.heldBy),
                _buildRow("Meeting ID:", meeting.meetingId!),
                _buildRow("Notes:", meeting.notes ?? "No Notes"),
                _buildRow(
                  "Photos:",
                  (meeting.photos == null || meeting.photos!.isEmpty)
                      ? "No Photos"
                      : meeting.photos!.join(", "),
                ),
                _buildRow("Time:", meeting.time.toString().substring(0, 16)),
                _buildRow("Venue:", meeting.venue),
                _buildRow("Village ID:", meeting.villageId.toString()),
                if (heldBy == meeting.heldBy) ...[
                  SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: onDelete,
                          label: Text("Delete"),
                          icon: Icon(
                            Icons.delete,
                            color: Colors.white,
                            size: 20,
                          ),
                          style: context.buttons.delete,
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: onEdit,
                          icon: Icon(Icons.edit, size: 20),
                          label: Text("Edit"),
                        ),
                      ),
                    ],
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

Widget _buildRow(String label, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4.0),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(label, style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        Expanded(flex: 3, child: Text(value)),
      ],
    ),
  );
}
