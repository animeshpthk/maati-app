import 'package:app_villagertracker/main.dart';
import 'package:app_villagertracker/models/family.dart';
import 'package:app_villagertracker/models/family_update.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:app_villagertracker/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class CustomListTileForFamilyUpdates extends StatefulWidget {
  final FamilyUpdate update;
  final String familyId;
  final String userId;
  final VoidCallback refresh;
  //final void Function(FamilyUpdate, int) onMemberEdit;

  const CustomListTileForFamilyUpdates({
    required this.update,
    required this.familyId,
    required this.userId,
    required this.refresh,
    //required this.onMemberEdit,
    super.key,
  });

  @override
  State<CustomListTileForFamilyUpdates> createState() =>
      _CustomListTileForFamilyUpdatesState();
}

class _CustomListTileForFamilyUpdatesState
    extends State<CustomListTileForFamilyUpdates> {
  bool expanded = false;
  late Family fullFamily;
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
    final size = MediaQuery.of(context).size;
    final scale = size.width / 400; // base reference width ≈ 400px

    int _accessLevel = context.watch<AccessLevelProvider>().accessLevel;
    Color levelColor = (_accessLevel - 1 == widget.update.status
        ? Theme.of(context).colorScheme.primaryContainer
        : widget.update.status == 4
        ? Theme.of(context).colorScheme.tertiaryContainer
        : Theme.of(context).colorScheme.secondaryContainer);

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: null,
      onLongPress: () => _showActionMenu(context, _accessLevel, scale),
      child: Card(
        elevation: 3,
        color: levelColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: EdgeInsets.all(16 * scale.clamp(0.8, 1.3)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Verification Stage ${widget.update.status}",
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 20 * scale.clamp(0.9, 1.3),
                ),
              ),
              SizedBox(height: 12 * scale),

              _buildRow("Update ID:", widget.update.updateId, scale: scale),
              _buildRow(
                "Update Name",
                widget.update.name.toString(),
                scale: scale,
              ),
              _buildRow(
                "Update Docs:",
                widget.update.docs == null || widget.update.docs!.isEmpty
                    ? "No Docs"
                    : widget.update.docs.toString(),
                scale: scale,
              ),
              _buildRow(
                "Update Choice Stage:",
                widget.update.currentStage,
                scale: scale,
              ),
              _buildRow(
                "Update Notes:",
                widget.update.notes ?? "None",
                scale: scale,
              ),

              SizedBox(height: 8 * scale),
              Text(
                "💡 Long-press to see actions",
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 12 * scale,
                  color: Colors.grey[700],
                ),
              ),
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
              if (accessLevel - 1 == widget.update.status) ...[
                ListTile(
                  leading: Icon(
                    Icons.check,
                    color: Colors.green,
                    size: iconSize,
                  ),
                  title: Text('Approve', style: textStyle),
                  onTap: () {
                    Navigator.pop(context);
                    _verifyAlertBox(true);
                  },
                ),
                ListTile(
                  leading: Icon(Icons.clear, color: Colors.red, size: iconSize),
                  title: Text('Deny', style: textStyle),
                  onTap: () {
                    Navigator.pop(context);
                    _verifyAlertBox(false);
                  },
                ),
              ],
              if (accessLevel == 1 && widget.update.status != 4) ...[
                ListTile(
                  leading: Icon(
                    Icons.edit,
                    color: Colors.orange,
                    size: iconSize,
                  ),
                  title: Text('Edit Update', style: textStyle),
                  onTap: () async {
                    Navigator.pop(context);
                    await context.push(
                      '/update_family_update/:villageId/${widget.userId}/${widget.familyId}',
                      extra: widget.update,
                    );
                    widget.refresh();
                  },
                ),
                ListTile(
                  leading: Icon(
                    Icons.delete,
                    color: Colors.red,
                    size: iconSize,
                  ),
                  title: Text('Delete Update', style: textStyle),
                  onTap: () {
                    Navigator.pop(context);
                    _deleteConfirmation();
                  },
                ),
              ],
              const Divider(),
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

  void _deleteConfirmation() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Delete update"),
          content: Text(
            "Are you sure you want to delete update ${widget.update.name} of family ${widget.familyId}",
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
                  type: "family",
                  userId: widget.userId,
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
                      .verifyFamilyUpdate(
                        FamilyUpdateVerifyPayload(
                          type: "family",
                          userId: widget.userId,
                          updateId: widget.update.updateId,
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

Widget _buildRow(String label, String value, {double? scale}) {
  return Padding(
    padding: EdgeInsets.symmetric(vertical: 4.0 * (scale ?? 1.0)),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14 * (scale ?? 1.0).clamp(0.85, 1.2),
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 14 * (scale ?? 1.0).clamp(0.85, 1.2),
              color: Colors.grey[800],
              height: 1.3,
            ),
          ),
        ),
      ],
    ),
  );
}
