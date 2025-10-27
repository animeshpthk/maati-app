import 'package:app_villagertracker/models/building.dart';
import 'package:flutter/material.dart';

class PlotStagesTile extends StatelessWidget {
  final bool isDone;
  final Stage stage;
  final VoidCallback onPressed;
  const PlotStagesTile({
    required this.isDone,
    required this.stage,
    required this.onPressed,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    Color bgColor = isDone
        ? Theme.of(context).colorScheme.primaryContainer
        : Theme.of(context).colorScheme.surfaceContainer;
    Color checkColor = isDone
        ? Theme.of(context).colorScheme.surfaceTint
        : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5);
    IconData checkIcon = isDone ? Icons.check_circle : Icons.cancel;
    return Padding(
      padding: EdgeInsetsDirectional.symmetric(vertical: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onPressed,
        child: Ink(
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadiusDirectional.circular(12),
          ),
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(checkIcon, color: checkColor),
                Expanded(child: Text(stage.name, textAlign: TextAlign.center)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
