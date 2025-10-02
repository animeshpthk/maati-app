import 'package:app_villagertracker/models/member_update.dart';
import 'package:flutter/material.dart';

class UpdateMemberUpdateScreen extends StatelessWidget {
  final MemberUpdate update;
  final String userId;

  const UpdateMemberUpdateScreen({
    super.key,
    required this.userId,
    required this.update,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Edit Member Update ${update.name}")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: UpdateMemberUpdateForm(update: update, userId: userId),
      ),
    );
  }
}
