import 'package:app_villagertracker/components/add_meeting_form/documents_field.dart';
import 'package:app_villagertracker/main.dart';
import 'package:app_villagertracker/models/plot_verification.dart';
import 'package:app_villagertracker/models/user.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:app_villagertracker/services/secure_storage.dart';
import 'package:app_villagertracker/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CustomListTileForPlotVerifications extends StatefulWidget {
  final String plotId;
  final PlotVerification plotv;
  final String userId;
  final VoidCallback refresh;
  final String? homeId; // ✅ optional for house context

  const CustomListTileForPlotVerifications({
    required this.plotId,
    required this.plotv,
    required this.userId,
    required this.refresh,
    this.homeId,
    super.key,
  });

  @override
  State<CustomListTileForPlotVerifications> createState() =>
      _CustomListTileForPlotVerificationsState();
}

class _CustomListTileForPlotVerificationsState
    extends State<CustomListTileForPlotVerifications> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();
  AppLogger logger = AppLogger();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleVerification(bool approves) async {
    if (!_formKey.currentState!.validate()) return;
    final comments = _controller.text;

    try {
      final output = await SingletonApiClient.apiClient.verifyPlotVerification(
        widget.plotId,
        widget.plotv.verificationId,
        PlotVerificationVerification(
          userId: widget.userId,
          comments: comments,
          status: approves ? 1 : -1,
        ),
      );

      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(output.message.toString())));
      widget.refresh();
      Navigator.pop(context);
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $error")));
    }
  }

  Future<void> _handleDelete() async {
    if (!_formKey.currentState!.validate()) return;
    final comments = _controller.text;

    try {
      final output = await SingletonApiClient.apiClient.deletePlotVerification(
        widget.plotId,
        widget.plotv.verificationId,
        PlotVerificationDelete(userId: widget.userId, comments: comments),
      );

      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(output.toString())));
      widget.refresh();
      Navigator.pop(context);
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $error")));
    }
  }

  void _verifyAlertBox(bool approves) {
    _controller.clear();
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
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () => _handleVerification(approves),
              child: const Text("Submit"),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteAlertBox() {
    _controller.clear();
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Confirm Deletion"),
          content: Form(
            key: _formKey,
            child: TextFormField(
              controller: _controller,
              decoration: const InputDecoration(
                hintText: "Enter Deletion Message",
              ),
              validator: (value) {
                if (value == null || value.isEmpty) return "Required";
                return null;
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: _handleDelete,
              style: context.buttons.delete,
              child: const Text("Delete"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    int userStatus = context.watch<AccessLevelProvider>().accessLevel;
    final size = MediaQuery.of(context).size;
    final scale = size.width / 400; // base width
    final titlePrefix = widget.homeId == null ? "Plot" : "Home"; // ✅ dynamic

    return Card(
      elevation: 3,
      color: Theme.of(context).colorScheme.tertiaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onLongPress: () => _showActionMenu(context, userStatus, scale),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "$titlePrefix Verification Stage ${widget.plotv.status}",
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _buildRow("Verification Name", widget.plotv.name),
              _buildRow("Comments", widget.plotv.notes),
              _buildRow(
                "Verification Docs:",
                widget.plotv.docs.isEmpty
                    ? "No Docs"
                    : widget.plotv.docs.join(", "),
              ),
              _buildRow("Inserted By:", widget.plotv.insertedBy),
              const SizedBox(height: 12),
              // existing action buttons remain unchanged
            ],
          ),
        ),
      ),
    );
  }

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
                    await _openPlotVerificationEditForm();
                    widget.refresh();
                  },
                ),
                ListTile(
                  leading: Icon(
                    Icons.delete,
                    color: Colors.red,
                    size: iconSize,
                  ),
                  title: Text('Delete Verification', style: textStyle),
                  onTap: _deleteAlertBox,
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
                  onTap: () => _verifyAlertBox(true),
                ),
                ListTile(
                  leading: Icon(
                    Icons.cancel,
                    color: Colors.red,
                    size: iconSize,
                  ),
                  title: Text('Decline Verification', style: textStyle),
                  onTap: () => _verifyAlertBox(false),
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

  Future<void> _openPlotVerificationEditForm() async {
    final _formKey = GlobalKey<FormState>();
    String comments = "";
    String name = "";
    List<String> urls = [];

    User? user = await AuthStorage.instance.getUser();

    if (mounted) {
      return showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (sContext) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(sContext).viewInsets.bottom + 30,
              left: 30,
              right: 30,
              top: 30,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  "Update Plot Verification ${widget.plotv.name}",
                  style: Theme.of(sContext).textTheme.headlineSmall,
                ),
                const SizedBox(height: 40),
                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        initialValue: widget.plotv.name,
                        decoration: const InputDecoration(
                          labelText: "Name",
                          border: OutlineInputBorder(),
                        ),
                        validator: (val) =>
                            val == null || val.isEmpty ? "Required" : null,
                        onSaved: (value) => setState(() {
                          name = value!.trim();
                        }),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        initialValue: widget.plotv.notes,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: "Comments",
                          border: OutlineInputBorder(),
                        ),
                        validator: (val) => val == null || val.isEmpty
                            ? "Enter comments"
                            : null,
                        onSaved: (value) => setState(() {
                          comments = value ?? "";
                        }),
                      ),
                      const SizedBox(height: 12),
                      DocumentsField(
                        initialValue: widget.plotv.docs,
                        onChanged: (changedUrls) => {
                          setState(() {
                            urls = changedUrls;
                          }),
                        },
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () async {
                          if (_formKey.currentState?.validate() ?? false) {
                            _formKey.currentState!.save();
                            final action = PlotVerificationPayload(
                              userId: user!.userId,
                              docs: urls,
                              notes: comments == widget.plotv.notes
                                  ? null
                                  : comments,
                              name: name == widget.plotv.name ? null : name,
                            );

                            try {
                              await SingletonApiClient.apiClient
                                  .updatePlotVerification(
                                    widget.plotId,
                                    widget.plotv.verificationId,
                                    action,
                                  );
                              if (sContext.mounted) {
                                Navigator.pop(sContext, true);
                                ScaffoldMessenger.of(sContext).showSnackBar(
                                  const SnackBar(
                                    content: Text("Plot Verification Updated!"),
                                  ),
                                );
                              }
                            } catch (err) {
                              if (sContext.mounted) {
                                ScaffoldMessenger.of(sContext).showSnackBar(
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
