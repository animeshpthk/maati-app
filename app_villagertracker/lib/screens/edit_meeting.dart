import 'package:app_villagertracker/components/update_meeting_form.dart';
import 'package:app_villagertracker/models/meeting.dart';
import 'package:flutter/material.dart';

class EditMeetingScreen extends StatelessWidget {
  final Meeting meeting;
  final String authUserId;

  const EditMeetingScreen({
    super.key,
    required this.meeting,
    required this.authUserId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Meeting")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: EditMeetingForm(meeting: meeting, authUserId: authUserId),
      ),
    );
  }
}
