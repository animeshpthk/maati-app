import 'package:app_villagertracker/components/custom_list_tile_for_members.dart';
import 'package:app_villagertracker/models/family.dart';
import 'package:app_villagertracker/screens/verify_family_updates.dart';
import 'package:app_villagertracker/screens/verify_member_updates.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

class CustomListTileForFamilies extends StatefulWidget {
  final FamilySmall family;
  final VoidCallback onEdit;
  final void Function(Member, String) onMemberEdit;

  const CustomListTileForFamilies({
    required this.family,
    required this.onEdit,
    required this.onMemberEdit,
    super.key,
  });

  @override
  State<CustomListTileForFamilies> createState() =>
      _CustomListTileForFamiliesState();
}

class _CustomListTileForFamiliesState extends State<CustomListTileForFamilies> {
  bool expanded = false;
  late Family fullFamily;
  bool isLoading = true;
  bool isError = false;
  AppLogger logger = AppLogger();
  Future getFullFamily() async {
    setState(() {
      isLoading = true;
      isError = false;
    });
    await SingletonApiClient.apiClient
        .getFamily(widget.family.familyId)
        .then(
          (family) => setState(() {
            logger.i(family.toJson((member) => member.toJson()));
            fullFamily = family.result!;
            isLoading = false;
            isError = false;
          }),
        )
        .catchError((error) {
          if (error is DioException) {
            logger.e(error.error, error: error);
            if (mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(error.error.toString())));
            }
          } else {
            logger.e(error, error: error);
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Unexpected Error: $error")),
              );
            }
          }
          setState(() {
            isLoading = false;
            isError = true;
          });
        });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Card(
          elevation: 3,
          color: Theme.of(context).colorScheme.tertiaryContainer,
          margin: const EdgeInsets.only(left: 12, right: 12, top: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Family Details",
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    ElevatedButton.icon(
                      icon: Icon(
                        expanded ? Icons.expand_less : Icons.expand_more,
                      ),
                      label: Text("View Members"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(
                          context,
                        ).colorScheme.secondaryContainer,
                        foregroundColor: Theme.of(
                          context,
                        ).colorScheme.onSecondaryContainer,
                      ),
                      onPressed: () {
                        setState(() => expanded = !expanded);
                        getFullFamily();
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Always visible rows
                _buildRow("Family ID:", widget.family.familyId),
                _buildRow("Mukhiya Name", widget.family.mukhiyaName.toString()),
                _buildRow("Mukhiya Photo:", widget.family.mukhiyaPhoto),
                _buildRow("Mukhiya Choice:", widget.family.relocationOption),

                // Expandable section
                AnimatedCrossFade(
                  firstChild: const SizedBox.shrink(),
                  secondChild: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!isLoading && !isError) ...[
                        Column(
                          children: fullFamily.members
                              .map(
                                (member) => Column(
                                  children: [
                                    CustomListTileForMembers(
                                      member: member,
                                      onVerify: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                VerifyMemberUpdateScreen(
                                                  familyId: fullFamily.familyId,
                                                  member: member,
                                                  userId: "user123",
                                                ),
                                          ),
                                        );
                                      },
                                      onEdit: () {
                                        widget.onMemberEdit(
                                          member,
                                          fullFamily.familyId,
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              )
                              .toList(),
                        ),
                      ],
                      if (isLoading && !isError)
                        Padding(
                          padding: EdgeInsetsDirectional.symmetric(
                            vertical: 10,
                          ),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      if (isError)
                        Center(
                          child: Icon(
                            Icons.warning,
                            size: 200,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurface.withValues(alpha: 0.15),
                          ),
                        ),
                      // Add more here...
                    ],
                  ),
                  crossFadeState: expanded
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  duration: const Duration(milliseconds: 300),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: IntrinsicHeight(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      VerifyFamilyUpdateScreen(
                                        userId: "user123",
                                        familyId: widget.family.familyId,
                                      ),
                                ),
                              );
                            },
                            icon: const Icon(
                              Icons.assignment_turned_in,
                              color: Colors.white,
                              size: 20,
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            label: const Text(
                              "Verify Updates",
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: widget.onEdit,
                            icon: const Icon(
                              Icons.add,
                              color: Colors.white,
                              size: 20,
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            label: const Text(
                              "Add Updates",
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Action buttons
      ],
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
