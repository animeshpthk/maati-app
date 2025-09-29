import 'package:app_villagertracker/components/add_plot_verification_form.dart';
import 'package:app_villagertracker/models/building.dart';
import 'package:flutter/material.dart';

class AddPlotVerificationScreen extends StatelessWidget {
  final Plot plot;
  final String userId;
  const AddPlotVerificationScreen({
    required this.plot,
    required this.userId,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Add Plot Verification")),
      body: Padding(
        padding: EdgeInsetsGeometry.all(40),
        child: AddPlotVerificationForm(plot: plot, userId: userId),
      ),
    );
  }
}
