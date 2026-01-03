import 'package:app_villagertracker/components/add_plot_form.dart';
import 'package:app_villagertracker/components/heroes.dart';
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
        child: LayoutBuilder(
          builder: (context, constraints) => Stack(
            children: [
              Positioned(
                top: constraints.maxHeight * 0.05,
                right: 0,
                left: 0,
                child: LogoHero(alpha: 0.4),
              ),
              Positioned(
                bottom: constraints.maxHeight * 0.1,
                right: 0,
                left: 0,
                child: LogoTextHero(alpha: 0.4),
              ),
              Positioned(
                top: constraints.maxHeight * 0.3,
                left: 0,
                right: 0,
                child: AddPlotForm(villageId: villageId),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
