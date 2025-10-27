import 'package:app_villagertracker/components/add_family_update_form.dart';
import 'package:app_villagertracker/models/family.dart';
import 'package:flutter/material.dart';

class EditFamilyScreen extends StatelessWidget {
  final Family family;
  final String userId;
  final String optionStage;

  const EditFamilyScreen({
    super.key,
    required this.userId,
    required this.family,
    required this.optionStage,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Family Update")),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
        child: AddFamilyUpdateForm(
          family: family,
          userId: userId,
          optionStage: optionStage,
        ),
      ),
    );
  }
}
