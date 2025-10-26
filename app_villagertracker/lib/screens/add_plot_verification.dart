import 'package:app_villagertracker/components/add_plot_verification_form.dart';
import 'package:flutter/material.dart';

class AddPlotVerificationScreen extends StatelessWidget {
  final String plotId;
  final String? homeId; // optional, required only for houses
  final String villageId;
  final String userId;
  final String typeId;

  const AddPlotVerificationScreen({
    required this.plotId,
    required this.villageId,
    required this.userId,
    required this.typeId,
    this.homeId,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final isHouse = homeId != null;
    return Scaffold(
      appBar: AppBar(
        title: Text("Add ${isHouse ? 'Home' : 'Plot'} Verification"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(40),
        child: AddPlotVerificationForm(
          typeId: typeId,
          plotId: plotId,
          homeId: homeId,
          villageId: villageId,
          userId: userId,
        ),
      ),
    );
  }
}
