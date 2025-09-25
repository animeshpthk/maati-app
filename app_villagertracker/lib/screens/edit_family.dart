import 'package:app_villagertracker/components/add_family_update_form.dart';
import 'package:app_villagertracker/models/family.dart';
import 'package:flutter/material.dart';

class EditFamilyScreen extends StatelessWidget {
  final FamilySmall family;

  const EditFamilyScreen({super.key, required this.family});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Family Update")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: AddFamilyUpdateForm(
          familyId: family.familyId,
          userId: "user123",
        ),
      ),
    );
  }
}
