import 'package:app_villagertracker/components/add_family_member_update_form.dart';
import 'package:app_villagertracker/models/family.dart';
import 'package:flutter/material.dart';

class EditFamilyMemberScreen extends StatelessWidget {
  final FamilySmall family;

  const EditFamilyMemberScreen({super.key, required this.family});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Family Member Update")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: AddFamilyMemberUpdateForm(family: family, userId: "user123"),
      ),
    );
  }
}
