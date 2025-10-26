import 'package:app_villagertracker/components/add_house_form.dart';
import 'package:flutter/material.dart';

class AddHouseScreen extends StatelessWidget {
  final String userId;
  final String villageId;
  const AddHouseScreen({
    required this.userId,
    required this.villageId,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Add House")),
      body: Padding(
        padding: EdgeInsetsGeometry.all(40),
        child: AddHouseForm(userId: userId, villageId: villageId),
      ),
    );
  }
}
