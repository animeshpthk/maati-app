import 'package:app_villagertracker/components/update_plot_verification_form.dart';
import 'package:app_villagertracker/models/plot_verification.dart';
import 'package:flutter/material.dart';

class UpdatePlotVerificationScreen extends StatelessWidget {
  final PlotVerification plotv;
  final String plotId;
  final String userId;
  const UpdatePlotVerificationScreen({
    required this.plotv,
    required this.userId,
    required this.plotId,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Update Plot Verification")),
      body: Padding(
        padding: EdgeInsetsGeometry.all(40),
        child: UpdatePlotVerificationForm(
          plotv: plotv,
          userId: userId,
          plotId: plotId,
        ),
      ),
    );
  }
}
