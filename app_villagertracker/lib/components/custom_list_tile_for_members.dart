import 'package:app_villagertracker/models/family.dart';
import 'package:flutter/material.dart';

class CustomListTileForMembers extends StatelessWidget {
  final Member member;
  final VoidCallback onTap;
  const CustomListTileForMembers({
    super.key,
    required this.member,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 0, right: 0, top: 12, bottom: 12),
      child: Card(
        elevation: 3,
        color: Theme.of(context).colorScheme.tertiaryContainer,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),
                _buildRow("Member name:", member.name),
                _buildRow("Member age:", member.age),
                _buildRow("Member gender:", member.gender),
                _buildRow("Member choice:", member.relocationOption),
                const SizedBox(height: 20),
                //ElevatedButton(
                //  onPressed: onEdit,
                //  style: ElevatedButton.styleFrom(
                //    backgroundColor: Theme.of(context).colorScheme.inversePrimary,
                //    shape: RoundedRectangleBorder(
                //      borderRadius: BorderRadius.circular(12),
                //    ),
                //  ),
                //  child: const Text(
                //    "View Member Updates",
                //    style: TextStyle(color: Colors.white),
                //  ),
                //),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget _buildRow(String label, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4.0),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(flex: 3, child: Text(value)),
      ],
    ),
  );
}
