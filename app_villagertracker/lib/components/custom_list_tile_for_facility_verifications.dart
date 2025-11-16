import 'package:app_villagertracker/components/add_meeting_form/documents_field.dart';
import 'package:app_villagertracker/main.dart';
import 'package:app_villagertracker/models/facilities.dart';
import 'package:app_villagertracker/models/user.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:app_villagertracker/services/secure_storage.dart';
import 'package:app_villagertracker/theme/theme.dart';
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
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();
  bool _expandedComments = false;

  // ---------------------------------------------------
  // VERIFICATION HANDLERS
  // ---------------------------------------------------
  Future<void> _handleVerification(bool approves) async {
    if (!_formKey.currentState!.validate()) return;
    final comments = _controller.text;

    try {
      final output = await SingletonApiClient.apiClient
          .verifyFacilityVerification(
            FacilityVerificationVerification(
              verificationId: widget.facv.verificationId,
              facilityId: widget.facv.facilityId,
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
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $error")));
    }
  }

  Future<void> _handleDelete() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final output = await SingletonApiClient.apiClient
          .deleteFacilityVerification(
            verificationId: widget.facv.verificationId,
            userId: {"userId": widget.userId},
          );

      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(output.message)));
      widget.refresh();
      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $error")));
    }
  }

  // ---------------------------------------------------
  // POPUP BOXES
  // ---------------------------------------------------
  void _verifyAlertBox(bool approves) {
    _controller.clear();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Enter ${approves ? "Approval" : "Denial"} Message"),
        content: Form(
          key: _formKey,
          child: TextFormField(
            controller: _controller,
            decoration: InputDecoration(
              hintText: "Enter ${approves ? "Approval" : "Denial"} message",
            ),
            validator: (v) => v == null || v.isEmpty ? "Required" : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => _handleVerification(approves),
            child: const Text("Submit"),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteAlertBox() {
    _controller.clear();

    return showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Confirm Delete"),
        content: Form(
          key: _formKey,
          child: TextFormField(
            controller: _controller,
            decoration: const InputDecoration(hintText: "Enter delete reason"),
            validator: (v) => v == null || v.isEmpty ? "Required" : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: context.buttons.delete,
            onPressed: _handleDelete,
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------
  // OPTIONS BOTTOM SHEET
  // ---------------------------------------------------
  void _showOptionsSheet(int accessLevel, double scaleW) {
    final textStyle = TextStyle(fontSize: 16 * scaleW);
    final iconSize = 24 * scaleW;

    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16 * scaleW)),
      ),
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            if (accessLevel == 1) ...[
              ListTile(
                leading: Icon(Icons.edit, size: iconSize, color: Colors.orange),
                title: Text("Update Verification", style: textStyle),
                onTap: () async {
                  Navigator.pop(context);
                  await _editFacilityVerificationForm(widget.facv);
                  widget.refresh();
                },
              ),
              ListTile(
                leading: Icon(Icons.delete, size: iconSize, color: Colors.red),
                title: Text("Delete Verification", style: textStyle),
                onTap: () {
                  Navigator.pop(context);
                  _deleteAlertBox();
                },
              ),
              const Divider(),
            ] else ...[
              ListTile(
                leading: Icon(
                  Icons.check_circle,
                  size: iconSize,
                  color: Colors.green,
                ),
                title: Text("Approve Verification", style: textStyle),
                onTap: () {
                  Navigator.pop(context);
                  _verifyAlertBox(true);
                },
              ),
              ListTile(
                leading: Icon(Icons.cancel, size: iconSize, color: Colors.red),
                title: Text("Decline Verification", style: textStyle),
                onTap: () {
                  Navigator.pop(context);
                  _verifyAlertBox(false);
                },
              ),
            ],
            ListTile(
              leading: Icon(Icons.close, size: iconSize),
              title: Text("Cancel", style: textStyle),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------
  // EDIT FORM
  // ---------------------------------------------------
  Future<void> _editFacilityVerificationForm(
    FacilityVerification initialValue,
  ) async {
    final _formKey = GlobalKey<FormState>();
    String comments = initialValue.notes;
    String name = initialValue.name;
    List<String> urls = initialValue.docs;

    User? user = await AuthStorage.instance.getUser();
    final parentContext = context;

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
                          labelText: "Headline",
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

                            logger.i("click");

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

  // ---------------------------------------------------
  // DATE FORMATTING HELPER
  // ---------------------------------------------------
  String _formatDateTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')} ${date.day}/${date.month}/${date.year.toString().substring(2)}';
  }

  // ---------------------------------------------------
  // MAIN BUILD
  // ---------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final scaleW = MediaQuery.of(context).size.width / 400;
    final scaleH = MediaQuery.of(context).size.height / 800;
    final accessLevel = context.watch<AccessLevelProvider>().accessLevel;

    final notes = widget.facv.notes;

    return Card(
      elevation: 3,
      color: Theme.of(context).colorScheme.tertiaryContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12 * scaleW),
      ),
      margin: EdgeInsets.symmetric(
        horizontal: 20 * scaleW,
        vertical: 10 * scaleH,
      ),
      child: InkWell(
        onTap: null,
        onLongPress: () => _showOptionsSheet(accessLevel, scaleW),
        borderRadius: BorderRadius.circular(12 * scaleW),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20 * scaleW,
            20 * scaleH,
            20 * scaleW,
            10 * scaleH,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // -----------------------------------------------------------
              // TOP BAR (insertedBy left, status right)
              // -----------------------------------------------------------
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.facv.insertedBy,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 14 * scaleW,
                      color: Colors.black.withAlpha(150),
                    ),
                  ),
                  Text(
                    RankExtension.fromStatus(
                      widget.facv.status,
                    ).outputName.toUpperCase(),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontSize: 14 * scaleW,
                      fontWeight: FontWeight.bold,
                      color: Colors.black.withAlpha(150),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 10 * scaleH),

              // -----------------------------------------------------------
              // CENTERED HEADLINE
              // -----------------------------------------------------------
              Center(
                child: Text(
                  widget.facv.name,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 18 * scaleW,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              SizedBox(height: 16 * scaleH),

              // -----------------------------------------------------------
              // EXPANDABLE NOTES (2-line limit with show more)
              // -----------------------------------------------------------
              Text(
                "Notes:",
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontSize: 14 * scaleW),
              ),

              SizedBox(height: 4 * scaleH),

              LayoutBuilder(
                builder: (context, constraints) {
                  final textSpan = TextSpan(
                    text: notes,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.copyWith(fontSize: 14 * scaleW),
                  );

                  final textPainter = TextPainter(
                    text: textSpan,
                    maxLines: 2,
                    textDirection: TextDirection.ltr,
                  );
                  textPainter.layout(maxWidth: constraints.maxWidth);

                  final exceedsTwoLines = textPainter.didExceedMaxLines;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: exceedsTwoLines
                            ? () => setState(
                                () => _expandedComments = !_expandedComments,
                              )
                            : null,
                        child: Text(
                          notes,
                          maxLines: _expandedComments ? null : 2,
                          overflow: _expandedComments
                              ? null
                              : TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(fontSize: 14 * scaleW),
                        ),
                      ),
                      if (exceedsTwoLines)
                        GestureDetector(
                          onTap: () => setState(
                            () => _expandedComments = !_expandedComments,
                          ),
                          child: Text(
                            _expandedComments ? "Show less" : "Show more",
                            style: TextStyle(
                              fontSize: 12 * scaleW,
                              color: Colors.blue,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),

              SizedBox(height: 12 * scaleH),

              // -----------------------------------------------------------
              // DOCUMENTS BUTTON (if documents exist)
              // -----------------------------------------------------------
              if (widget.facv.docs.isNotEmpty)
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: Icon(Icons.link, size: 18 * scaleW),
                        label: Text(
                          "View Docs",
                          style: TextStyle(fontSize: 14 * scaleW),
                        ),
                        onPressed: () {
                          // Add document viewing logic here
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.tertiaryFixedDim,
                          foregroundColor: Theme.of(
                            context,
                          ).colorScheme.onTertiaryFixed,
                        ),
                      ),
                    ),
                  ],
                ),

              SizedBox(height: 12 * scaleH),

              // -----------------------------------------------------------
              // BOTTOM TIMESTAMP BAR
              // -----------------------------------------------------------
              Container(
                padding: EdgeInsets.symmetric(vertical: 8 * scaleH),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: Colors.black.withAlpha(50),
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Created: ${_formatDateTime(widget.facv.insertedAt)}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                fontSize: 12 * scaleW,
                                color: Colors.black.withAlpha(150),
                              ),
                        ),
                        Text(
                          'by ${widget.facv.insertedBy}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                fontSize: 11 * scaleW,
                                color: Colors.black.withAlpha(120),
                              ),
                        ),
                      ],
                    ),
                    if (widget.facv.verifiedBy.isNotEmpty)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Verified: ${_formatDateTime(widget.facv.verifiedAt)}',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  fontSize: 12 * scaleW,
                                  color: Colors.black.withAlpha(150),
                                ),
                          ),
                          Text(
                            'by ${widget.facv.verifiedBy}',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  fontSize: 11 * scaleW,
                                  color: Colors.black.withAlpha(120),
                                ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
