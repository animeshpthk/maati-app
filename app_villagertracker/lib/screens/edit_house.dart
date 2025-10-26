import 'package:app_villagertracker/components/add_house_form.dart';
import 'package:app_villagertracker/models/house.dart';
import 'package:flutter/material.dart';

class EditHouseScreen extends StatelessWidget {
  final String userId;
  final String villageId;
  final House initialData;
  const EditHouseScreen({
    required this.userId,
    required this.villageId,
    required this.initialData,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Edit House")),
      body: Padding(
        padding: EdgeInsetsGeometry.all(40),
        child: AddHouseForm(
          userId: userId,
          villageId: villageId,
          initialData: initialData,
        ),
      ),
    );
  }
}
