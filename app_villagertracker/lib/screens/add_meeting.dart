import 'package:app_villagertracker/components/add_meeting_form.dart';
import 'package:flutter/material.dart';

class AddMeetingScreen extends StatelessWidget {
  final String heldBy;
  final String villageId;
  const AddMeetingScreen({
    required this.heldBy,
    required this.villageId,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Add Meeting")),
      body: Padding(
        padding: EdgeInsetsGeometry.all(40),
        child: AddMeetingForm(heldBy: heldBy, villageId: villageId),
      ),
    );
  }
}
