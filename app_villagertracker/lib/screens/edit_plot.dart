import 'package:app_villagertracker/components/heroes.dart';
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
        padding: const EdgeInsets.all(40),
        child: Stack(
          children: [
            Positioned(top: 60, left: 0, child: LogoHero(alpha: 0.4)),
            Positioned(bottom: 80, left: 170, child: LogoTextHero(alpha: 0.4)),
            Center(child: EditPlotForm(plot: plot)),
          ],
        ),
      ),
    );
  }
}
