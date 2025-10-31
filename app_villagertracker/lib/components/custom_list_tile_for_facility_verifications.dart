import 'package:app_villagertracker/components/add_meeting_form/documents_field.dart';
import 'package:app_villagertracker/main.dart';
import 'package:app_villagertracker/models/facilities.dart';
import 'package:app_villagertracker/models/user.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:app_villagertracker/services/secure_storage.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CustomListTileForFacilityVerifications extends StatefulWidget {
  final FacilityVerification facv;
  final String userId;
  final VoidCallback refresh;

  const CustomListTileForFacilityVerifications({
    required this.facv,
    required this.userId,
    required this.refresh,
    super.key,
  });

  @override
  State<CustomListTileForFacilityVerifications> createState() =>
      _CustomListTileForFacilityVerificationsState();
}

class _CustomListTileForFacilityVerificationsState
    extends State<CustomListTileForFacilityVerifications> {
  AppLogger logger = AppLogger();

  // Future<void> _handleVerification(bool approves) async {
  //   if (!_formKey.currentState!.validate()) return;
  //   final comments = _controller.text;
  //
  //   try {
  //     final output = await SingletonApiClient.apiClient
  //         .verifyFacilityVerification(
  //           widget.plotId,
  //           widget.facv.verificationId,
  //           FacilityVerificationVerification(
  //             userId: widget.userId,
  //             comments: comments,
  //             status: approves ? 1 : -1,
  //           ),
  //         );
  //
  //     if (!context.mounted) return;
  //     ScaffoldMessenger.of(
  //       context,
  //     ).showSnackBar(SnackBar(content: Text(output.message.toString())));
  //     widget.refresh();
  //     Navigator.pop(context);
  //   } catch (error) {
  //     if (!context.mounted) return;
  //     ScaffoldMessenger.of(
  //       context,
  //     ).showSnackBar(SnackBar(content: Text("Error: $error")));
  //   }
  // }

  // void _verifyAlertBox(bool approves) {
  //   _controller.clear();
  //   showDialog(
  //     context: context,
  //     builder: (context) {
  //       return AlertDialog(
  //         title: Text("Enter ${approves ? "Approval" : "Denial"} Message"),
  //         content: Form(
  //           key: _formKey,
  //           child: TextFormField(
  //             controller: _controller,
  //             decoration: InputDecoration(
  //               hintText: "Enter ${approves ? "Approval" : "Denial"} Message",
  //             ),
  //             validator: (value) {
  //               if (value == null || value.isEmpty) return "Required";
  //               return null;
  //             },
  //           ),
  //         ),
  //         actions: [
  //           TextButton(
  //             onPressed: () => Navigator.pop(context),
  //             child: Text("Cancel"),
  //           ),
  //           ElevatedButton(
  //             onPressed: () => _handleVerification(approves),
  //             child: const Text("Submit"),
  //           ),
  //         ],
  //       );
  //     },
  //   );
  // }

  // Future<void> _deleteAlertBox() {
  //   _controller.clear();
  //   return showDialog(
  //     context: context,
  //     builder: (context) {
  //       return AlertDialog(
  //         title: const Text("Confirm Deletion"),
  //         content: Form(
  //           key: _formKey,
  //           child: TextFormField(
  //             controller: _controller,
  //             decoration: const InputDecoration(
  //               hintText: "Enter Deletion Message",
  //             ),
  //             validator: (value) {
  //               if (value == null || value.isEmpty) return "Required";
  //               return null;
  //             },
  //           ),
  //         ),
  //         actions: [
  //           TextButton(
  //             onPressed: () => Navigator.pop(context),
  //             child: Text("Cancel"),
  //           ),
  //           ElevatedButton(
  //             onPressed: _handleDelete,
  //             style: context.buttons.delete,
  //             child: const Text("Delete"),
  //           ),
  //         ],
  //       );
  //     },
  //   );
  // }
  void _showActionMenu(BuildContext context, int accessLevel, double scale) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        final textStyle = TextStyle(fontSize: 16 * scale.clamp(0.9, 1.2));
        final iconSize = 24 * scale.clamp(0.9, 1.3);

        return SafeArea(
          child: Wrap(
            children: [
              if (accessLevel == 1) ...[
                ListTile(
                  leading: Icon(
                    Icons.edit,
                    color: Colors.orange,
                    size: iconSize,
                  ),
                  title: Text('Update Verification', style: textStyle),
                  onTap: () async {
                    await _editFacilityVerificationForm(widget.facv);
                    widget.refresh();
                    if (context.mounted) Navigator.of(context).pop();
                  },
                ),
                ListTile(
                  leading: Icon(
                    Icons.delete,
                    color: Colors.red,
                    size: iconSize,
                  ),
                  title: Text('Delete Verification', style: textStyle),
                  onTap: () {
                    if (context.mounted) Navigator.of(context).pop();
                  }, //_deleteAlertBox,
                ),
                const Divider(),
              ] else ...[
                ListTile(
                  leading: Icon(
                    Icons.check_circle,
                    color: Colors.green,
                    size: iconSize,
                  ),
                  title: Text('Approve Verification', style: textStyle),
                  // onTap: () => _verifyAlertBox(true),
                ),
                ListTile(
                  leading: Icon(
                    Icons.cancel,
                    color: Colors.red,
                    size: iconSize,
                  ),
                  title: Text('Decline Verification', style: textStyle),
                  // onTap: () => _verifyAlertBox(false),
                ),
              ],
              ListTile(
                leading: Icon(Icons.close, size: iconSize),
                title: Text('Cancel', style: textStyle),
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    int userStatus = context.watch<AccessLevelProvider>().accessLevel;
    final size = MediaQuery.of(context).size;
    final scale = size.width / 400; // base width
    return Card(
      elevation: 3,
      color: Theme.of(context).colorScheme.tertiaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: null,
        onLongPress: () => _showActionMenu(context, userStatus, scale),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Stage ${widget.facv.status}",
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _buildRow("Verification Name", widget.facv.name),
              _buildRow("Notes", widget.facv.notes),
              _buildRow(
                "Verification Docs:",
                widget.facv.docs.isEmpty
                    ? "No Docs"
                    : widget.facv.docs.join(", "),
              ),
              const SizedBox(height: 12),
              // existing action buttons remain unchanged
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _editFacilityVerificationForm(
    FacilityVerification initialValue,
  ) async {
    final _formKey = GlobalKey<FormState>();
    String comments = initialValue.notes;
    String name = initialValue.name;
    List<String> urls = initialValue.docs;

    User? user = await AuthStorage.instance.getUser();
    final parentContext = context; // Store the parent context
    if (mounted) {
      return showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (context) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom + 30,
              left: 30,
              right: 30,
              top: 30,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  "Update Facility Verification",
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 40),
                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        initialValue: initialValue.name,
                        decoration: const InputDecoration(
                          labelText: "Name",
                          border: OutlineInputBorder(),
                        ),
                        validator: (val) =>
                            val == null || val.isEmpty ? "Required" : null,
                        onSaved: (value) => name = value!.trim(),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        initialValue: initialValue.notes,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: "Comments",
                          border: OutlineInputBorder(),
                        ),
                        validator: (val) => val == null || val.isEmpty
                            ? "Enter comments"
                            : null,
                        onSaved: (value) => comments = value ?? "",
                      ),
                      const SizedBox(height: 12),
                      DocumentsField(
                        initialValue: initialValue.docs,
                        onChanged: (changedUrls) => urls = changedUrls,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () async {
                          if (_formKey.currentState?.validate() ?? false) {
                            _formKey.currentState!.save();

                            logger.i("click"); // This should now work

                            final action = FacilityVerificationUpdate(
                              userId: user!.userId,
                              docs: urls == initialValue.docs ? null : urls,
                              notes: comments == initialValue.notes
                                  ? null
                                  : comments,
                              name: name == initialValue.name ? null : name,
                            );

                            try {
                              await SingletonApiClient.apiClient
                                  .updateFacilityVerification(
                                    update: action,
                                    verificationId: initialValue.verificationId,
                                  );

                              // Use the stored parent context instead of bottom sheet context
                              if (context.mounted) {
                                Navigator.pop(context);
                              }

                              if (parentContext.mounted) {
                                ScaffoldMessenger.of(
                                  parentContext,
                                ).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "Facility Verification submitted!",
                                    ),
                                  ),
                                );
                              }
                              widget.refresh();
                            } catch (err) {
                              if (context.mounted) {
                                Navigator.pop(context);
                              }
                              if (parentContext.mounted) {
                                ScaffoldMessenger.of(
                                  parentContext,
                                ).showSnackBar(
                                  SnackBar(content: Text("Error: $err")),
                                );
                              }
                            }
                          }
                        },
                        child: const Text("Submit"),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
    }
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
