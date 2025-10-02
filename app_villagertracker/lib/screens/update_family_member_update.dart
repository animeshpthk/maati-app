import 'package:app_villagertracker/components/update_family_member_update_form.dart';
import 'package:app_villagertracker/models/member_update.dart';
import 'package:flutter/material.dart';

class UpdateMemberUpdateScreen extends StatelessWidget {
  final MemberUpdate update;
  final String userId;
  final String nameUpdate;
  final String familyId;

  const UpdateMemberUpdateScreen({
    super.key,
    required this.userId,
    required this.update,
    required this.nameUpdate,
    required this.familyId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Edit Member Update ${update.name}")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: UpdateMemberUpdateForm(
          update: update,
          userId: userId,
          nameUpdate: nameUpdate,
          familyId: familyId,
        ),
      ),
    );
  }
}
