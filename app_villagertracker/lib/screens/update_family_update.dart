import 'package:app_villagertracker/components/update_family_update_form.dart';
import 'package:app_villagertracker/models/family_update.dart';
import 'package:flutter/material.dart';

class UpdateFamilyUpdateScreen extends StatelessWidget {
  final FamilyUpdate update;
  final String familyId;
  final String userId;

  const UpdateFamilyUpdateScreen({
    super.key,
    required this.userId,
    required this.update,
    required this.familyId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Edit Family Update ${update.name}")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: UpdateFamilyUpdateForm(
          familyId: familyId,
          update: update,
          userId: userId,
        ),
      ),
    );
  }
}
