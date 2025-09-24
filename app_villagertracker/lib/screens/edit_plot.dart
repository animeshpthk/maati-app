import 'package:app_villagertracker/components/update_plot_form.dart';
import 'package:app_villagertracker/models/building.dart';
import 'package:flutter/material.dart';

class EditPlotScreen extends StatelessWidget {
  final Plot plot;

  const EditPlotScreen({super.key, required this.plot});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Plot")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: EditPlotForm(plot: plot),
      ),
    );
  }
}
