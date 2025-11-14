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
  final String? homeId;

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

  bool _expandedComments = false; // NEW: For expandable comments

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ---------------------------------------------------
  // VERIFICATION HANDLERS
  // ---------------------------------------------------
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
    } catch (err) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $err")));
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
    } catch (err) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $err")));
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
  // EDIT FORM (placeholder / unchanged)
  // ---------------------------------------------------
  Future<void> _openPlotVerificationEditForm() async {
    // unchanged (you didn't provide the original, so kept blank)
  }

  // ---------------------------------------------------
  // OPTIONS BOTTOM SHEET (unchanged)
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
                  await _openPlotVerificationEditForm();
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
  // MAIN BUILD
  // ---------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final scaleW = MediaQuery.of(context).size.width / 400;
    final scaleH = MediaQuery.of(context).size.height / 800;
    final accessLevel = context.watch<AccessLevelProvider>().accessLevel;

    final comments = widget.plotv.notes;
    final isLong = comments.length > 60; // threshold for 1-line cutoff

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
              // TOP BAR (username left, status right)
              // -----------------------------------------------------------
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.plotv.insertedBy,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 14 * scaleW,
                      color: Colors.black.withAlpha(150),
                    ),
                  ),
                  Text(
                    RankExtension.fromStatus(
                      widget.plotv.status,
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

              // Keep insertedAt commented out
              // Text(widget.plotv.insertedAt.toString()),

              // -----------------------------------------------------------
              // CENTERED HEADLINE
              // -----------------------------------------------------------
              Center(
                child: Text(
                  widget.plotv.name,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 18 * scaleW,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              SizedBox(height: 20 * scaleH),

              // -----------------------------------------------------------
              // EXPANDABLE COMMENTS
              // -----------------------------------------------------------
              Text(
                "Comments:",
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontSize: 14 * scaleW),
              ),

              SizedBox(height: 4),

              GestureDetector(
                onTap: isLong
                    ? () =>
                          setState(() => _expandedComments = !_expandedComments)
                    : null,
                child: AnimatedCrossFade(
                  duration: const Duration(milliseconds: 200),
                  crossFadeState: !_expandedComments
                      ? CrossFadeState.showFirst
                      : CrossFadeState.showSecond,
                  firstChild: Text(
                    comments,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.copyWith(fontSize: 14 * scaleW),
                  ),
                  secondChild: Text(
                    comments,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.copyWith(fontSize: 14 * scaleW),
                  ),
                ),
              ),

              if (isLong)
                Text(
                  _expandedComments ? "Show Less" : "Show More",
                  textAlign: TextAlign.right,
                  style: TextStyle(fontSize: 12 * scaleW, color: Colors.blue),
                ),

              SizedBox(height: 12),

              // -----------------------------------------------------------
              // DOCUMENTS
              // -----------------------------------------------------------
              Text(
                "Documents:",
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontSize: 14 * scaleW),
              ),
              SizedBox(height: 4),
              Text(
                widget.plotv.docs.isEmpty
                    ? "No Docs"
                    : widget.plotv.docs.join(", "),
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(fontSize: 14 * scaleW),
              ),

              SizedBox(height: 20 * scaleH),

              // -----------------------------------------------------------
              // DOCS BUTTON
              // -----------------------------------------------------------
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: Icon(Icons.link, size: 18 * scaleW),
                      label: Text(
                        "Docs",
                        style: TextStyle(fontSize: 14 * scaleW),
                      ),
                      onPressed: () {},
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
            ],
          ),
        ),
      ),
    );
  }
}
