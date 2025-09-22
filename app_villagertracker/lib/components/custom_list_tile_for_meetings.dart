import 'package:app_villagertracker/models/meeting.dart';
import 'package:flutter/material.dart';

class CustomListTileForMeetings extends StatelessWidget {
  final Meeting meeting;
  const CustomListTileForMeetings({required this.meeting, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Material(
        color: Theme.of(context).colorScheme.primaryContainer,
        textStyle: TextStyle(
          color: Theme.of(context).colorScheme.onPrimaryContainer,
        ),
        child: InkWell(
          child: Padding(
            padding: EdgeInsetsGeometry.all(10),
            child: Column(
              children: [
                Text(meeting.attendees.toString()),
                Text(meeting.docs?.toString() ?? "No Documents"),
                Text(meeting.heldBy.toString()),
                Text(meeting.meetingId.toString()),
                Text(meeting.notes?.toString() ?? "No Notes"),
                Text(
                  (meeting.photos?.toString() ?? "No Photos") == "[]"
                      ? "No Photos"
                      : (meeting.photos?.toString() ?? "No Photos"),
                ),
                Text(meeting.time.toString()),
                Text(meeting.venue.toString()),
                Text(meeting.villageId.toString()),
              ],
            ),
          ),
          onTap: () {},
        ),
      ),
    );
  }
}
