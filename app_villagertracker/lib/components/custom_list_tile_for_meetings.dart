import 'package:app_villagertracker/models/meeting.dart';
import 'package:flutter/material.dart';

class CustomListTileForMeetings extends StatelessWidget {
  final Meeting meeting;
  const CustomListTileForMeetings({required this.meeting, super.key});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(meeting.venue.toString()),
      subtitle: Text(
        meeting.notes.toString() == "null" ? "None" : meeting.notes.toString(),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 5,
        children: [
          Text('By ${meeting.heldBy}'),
          Text(
            '${meeting.time.day}/${meeting.time.month}/${meeting.time.year}',
          ),
        ],
      ),
      onTap: () {},
    );
  }
}
