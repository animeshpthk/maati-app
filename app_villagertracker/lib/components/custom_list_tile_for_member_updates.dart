import 'package:app_villagertracker/main.dart';
import 'package:app_villagertracker/models/family.dart';
import 'package:app_villagertracker/models/member_update.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CustomListTileForMemberUpdates extends StatefulWidget {
  final Member fullMember;
  final MemberUpdate update;
  final String familyId;
  final String userId;
  final VoidCallback refresh;
  //final void Function(MemberUpdate, int) onMemberEdit;

  const CustomListTileForMemberUpdates({
    required this.fullMember,
    required this.update,
    required this.familyId,
    required this.userId,
    required this.refresh,
    //required this.onMemberEdit,
    super.key,
  });

  @override
  State<CustomListTileForMemberUpdates> createState() =>
      _CustomListTileForMemberUpdatesState();
}

class _CustomListTileForMemberUpdatesState
    extends State<CustomListTileForMemberUpdates> {
  bool expanded = false;
  bool isLoading = true;
  bool isError = false;
  AppLogger logger = AppLogger();
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    int _accessLevel = context.watch<AccessLevelProvider>().accessLevel;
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
                      "Verification Stage ${widget.update.status}",
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton.filled(
                      onPressed: _deleteConfirmation,
                      icon: Icon(Icons.delete, color: Colors.white),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.red,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Always visible rows
                _buildRow("Update ID:", widget.update.updateId),
                _buildRow("Update Name", widget.update.name.toString()),
                _buildRow(
                  "Update Docs:",
                  widget.update.docs.isEmpty
                      ? "No Docs"
                      : widget.update.docs.toString(),
                ),
                _buildRow("Update Choice Stage:", widget.update.currentStage),
                _buildRow("Update Notes:", widget.update.notes ?? "None"),
                const SizedBox(height: 12),

                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: IntrinsicHeight(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (widget.update.status == 4) SizedBox.shrink(),
                        if (_accessLevel - 1 == widget.update.status) ...[
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                _verifyAlertBox(true);
                              },
                              icon: const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 20,
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              label: const Text(
                                "Approve",
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                _verifyAlertBox(false);
                              }, //widget.onEdit,
                              icon: const Icon(
                                Icons.clear,
                                color: Colors.white,
                                size: 20,
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              label: const Text(
                                "Deny",
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                        if (_accessLevel == 1 && widget.update.status != 4) ...[
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {},
                              icon: const Icon(
                                Icons.edit,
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
                                "Edit Update",
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _deleteConfirmation,
                              icon: Icon(Icons.delete, color: Colors.white),
                              label: Text(
                                "Delete",
                                style: TextStyle(color: Colors.white),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ],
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

  void _deleteConfirmation() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Delete update"),
          content: Text(
            "Are you sure you want to delete update ${widget.update.name} for ${widget.fullMember.name}",
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                final deletereq = UpdateDelete(
                  type: "member",
                  userId: widget.userId,
                  age: widget.fullMember.age,
                  gender: widget.fullMember.gender,
                  name: widget.fullMember.name,
                  familyId: widget.familyId,
                  updateId: widget.update.updateId,
                );
                logger.i(deletereq.toJson().toString());
                try {
                  final output = await SingletonApiClient.apiClient
                      .deleteFamilyorMemberUpdate(deletereq);

                  if (!context.mounted) return; // <-- SAFETY CHECK

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(output.message.toString())),
                  );

                  widget.refresh(); // call parent refresh
                  Navigator.pop(context); // close dialog
                } catch (error) {
                  logger.e(error: error, error);
                  if (!context.mounted) return; // <-- SAFETY CHECK
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text("Error: $error")));
                } finally {}
              },
              child: Text("Delete"),
            ),
          ],
        );
      },
    );
  }

  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();
  void _verifyAlertBox(bool approves) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Enter ${approves ? "Approval" : "Denial"} Message"),
          content: Form(
            key: _formKey,
            child: TextFormField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: "Enter ${approves ? "Approval" : "Denial"} Message",
              ),
              validator: (value) {
                if (value == null || value.isEmpty) return "Required";
                return null;
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!_formKey.currentState!.validate()) return;

                final comments = _controller.text;

                try {
                  final output = await SingletonApiClient.apiClient
                      .verifyMemberUpdate(
                        MemberUpdateVerifyPayload(
                          type: "member",
                          userId: widget.userId,
                          updateId: widget.update.updateId,
                          age: widget.fullMember.age,
                          gender: widget.fullMember.gender,
                          name: widget.fullMember.name,
                          comments: comments,
                          familyId: widget.familyId,
                          status: approves ? 1 : -1,
                        ),
                      );

                  if (!context.mounted) return; // <-- SAFETY CHECK

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(output.message.toString())),
                  );

                  widget.refresh(); // call parent refresh
                  Navigator.pop(context); // close dialog
                } catch (error) {
                  logger.e(error: error, error);
                  if (!context.mounted) return; // <-- SAFETY CHECK
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text("Error: $error")));
                } finally {}
              },
              child: Text("Submit"),
            ),
          ],
        );
      },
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
