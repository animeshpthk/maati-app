import 'package:app_villagertracker/components/add_family_member_update_form.dart';
import 'package:app_villagertracker/models/family.dart';
import 'package:flutter/material.dart';

class EditFamilyMemberScreen extends StatelessWidget {
  final Member member;
  final String userId;
  final String familyId;

  const EditFamilyMemberScreen({
    super.key,
    required this.member,
    required this.userId,
    required this.familyId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Update ${member.name}")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: AddFamilyMemberUpdateForm(
          member: member,
          userId: userId,
          familyId: familyId,
        ),
      ),
    );
  }
}
