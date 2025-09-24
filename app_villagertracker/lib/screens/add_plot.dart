import 'package:app_villagertracker/components/add_plot_form.dart';
import 'package:flutter/material.dart';

class AddPlotScreen extends StatelessWidget {
  final String villageId;
  const AddPlotScreen({required this.villageId, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Add Plot")),
      body: Padding(
        padding: EdgeInsetsGeometry.all(40),
        child: AddPlotForm(villageId: villageId),
      ),
    );
  }
}
