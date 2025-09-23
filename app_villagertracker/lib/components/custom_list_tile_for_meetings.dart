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
    return Stack(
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
                  "Meeting Details",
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
              ],
            ),
          ),
        ),

        // Delete button in the top-right corner
        if (heldBy == meeting.heldBy)
          Positioned(
            right: 25,
            top: 25,
            child: GestureDetector(
              onTap: onDelete,
              child: Container(
                decoration: ShapeDecoration(
                  color: Colors.redAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12), // squircle corners
                  ),
                ),
                padding: EdgeInsets.all(8),
                child: Icon(Icons.delete, color: Colors.white, size: 20),
              ),
            ),
          ),
        if (heldBy == meeting.heldBy)
          Positioned(
            right: 25,
            bottom: 25,
            child: GestureDetector(
              onTap: onEdit,
              child: Container(
                decoration: ShapeDecoration(
                  color: Colors.blueAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12), // squircle corners
                  ),
                ),
                padding: EdgeInsets.all(8),
                child: Icon(Icons.edit, color: Colors.white, size: 20),
              ),
            ),
          ),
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
