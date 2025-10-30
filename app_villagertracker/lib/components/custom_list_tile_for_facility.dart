import 'package:app_villagertracker/models/facilities.dart';
import 'package:flutter/material.dart';

class FacilityListTile extends StatelessWidget {
  final Facility facility;
  final VoidCallback onTap;
  const FacilityListTile({
    required this.facility,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      color: Theme.of(context).colorScheme.tertiaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(25, 25, 25, 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Header row (Mukhiya and status)
              Text(
                facility.name,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              // Action row
            ],
          ),
        ),
      ),
    );
  }
}
