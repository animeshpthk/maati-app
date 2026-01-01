import 'package:app_villagertracker/components/update_family_update_form.dart';
import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:app_villagertracker/main.dart';
import 'package:app_villagertracker/models/family.dart';
import 'package:app_villagertracker/models/family_update.dart';
import 'package:app_villagertracker/models/user.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:app_villagertracker/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CustomListTileForFamilyUpdates extends StatefulWidget {
  final FamilyUpdate update;
  final String familyId;
  final String userId;
  final VoidCallback refresh;
  final String? currentStageName;

  const CustomListTileForFamilyUpdates({
    required this.update,
    required this.familyId,
    required this.userId,
    required this.refresh,
    this.currentStageName,
    super.key,
  });

  @override
  State<CustomListTileForFamilyUpdates> createState() =>
      _CustomListTileForFamilyUpdatesState();
}

class _CustomListTileForFamilyUpdatesState
    extends State<CustomListTileForFamilyUpdates> {
  bool _expandedComments = false;
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();
  AppLogger logger = AppLogger();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ---------------------------------------------------
  // COLOR SCHEME HELPER
  // ---------------------------------------------------
  Color _getCardColor(BuildContext context, int accessLevel) {
    final colorScheme = Theme.of(context).colorScheme;

    // If status is 4 (immutable), use tertiary container
    if (widget.update.status == 4) {
      return colorScheme.tertiaryContainer.withValues(alpha: 0.7);
    }

    // If current user can verify/edit this (accessLevel-1 matches status), use primary container
    if (accessLevel - 1 == widget.update.status) {
      return colorScheme.primaryContainer;
    }

    // Default case - use secondary container
    return colorScheme.secondaryContainer;
  }

  Color _getCardSurfaceColor(BuildContext context, int accessLevel) {
    final colorScheme = Theme.of(context).colorScheme;

    // If status is 4 (immutable), use tertiary fixed dim
    if (widget.update.status == 4) {
      return colorScheme.tertiaryFixedDim.withValues(alpha: 0.8);
    }

    // If current user can verify/edit this (accessLevel-1 matches status), use primary fixed dim
    if (accessLevel - 1 == widget.update.status) {
      return colorScheme.primaryFixedDim;
    }

    // Default case - use secondary fixed dim
    return colorScheme.secondaryFixedDim;
  }

  // ---------------------------------------------------
  // VERIFICATION HANDLERS
  // ---------------------------------------------------
  Future<void> _handleVerification(bool approves) async {
    if (!_formKey.currentState!.validate()) return;
    final comments = _controller.text;

    try {
      final output = await SingletonApiClient.apiClient.verifyFamilyUpdate(
        FamilyUpdateVerifyPayload(
          type: "family",
          userId: widget.userId,
          updateId: widget.update.updateId,
          comments: comments,
          familyId: widget.familyId,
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
    final comments = _controller.text;

    try {
      final deletereq = UpdateDelete(
        type: "family",
        userId: widget.userId,
        familyId: widget.familyId,
        updateId: widget.update.updateId,
      );

      final output = await SingletonApiClient.apiClient
          .deleteFamilyorMemberUpdate(deletereq);

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(output.message.toString())));

      widget.refresh();
      Navigator.pop(context);
    } catch (error) {
      logger.e(error: error, error);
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
            if (accessLevel == 1 && widget.update.status != 4) ...[
              ListTile(
                leading: Icon(Icons.edit, size: iconSize, color: Colors.orange),
                title: Text("Edit Update", style: textStyle),
                onTap: () async {
                  Navigator.pop(context);
                  if (context.mounted) {
                    return showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      builder: (sContext) {
                        return Padding(
                          padding: EdgeInsets.only(
                            bottom:
                                MediaQuery.of(sContext).viewInsets.bottom + 30,
                            left: 30,
                            right: 30,
                            top: 30,
                          ),
                          child: ListView(
                            children: [
                              Text(
                                "Update ${widget.update.name}",
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineSmall,
                              ),
                              SizedBox(height: 20),
                              UpdateFamilyUpdateForm(
                                update: widget.update,
                                familyId: widget.familyId,
                                userId: widget.userId,
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  }
                  widget.refresh();
                },
              ),
              ListTile(
                leading: Icon(Icons.delete, size: iconSize, color: Colors.red),
                title: Text("Delete Update", style: textStyle),
                onTap: () {
                  Navigator.pop(context);
                  _deleteAlertBox();
                },
              ),
              const Divider(),
            ] else if (accessLevel - 1 == widget.update.status) ...[
              ListTile(
                leading: Icon(
                  Icons.check_circle,
                  size: iconSize,
                  color: Colors.green,
                ),
                title: Text("Approve Update", style: textStyle),
                onTap: () {
                  Navigator.pop(context);
                  _verifyAlertBox(true);
                },
              ),
              ListTile(
                leading: Icon(Icons.cancel, size: iconSize, color: Colors.red),
                title: Text("Decline Update", style: textStyle),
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
  // DATE FORMATTING HELPER
  // ---------------------------------------------------
  String _formatDateTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')} ${date.day}/${date.month}/${date.year.toString().substring(2)}';
  }

  String _formatDateString(String dateString) {
    try {
      DateTime date = DateTime.parse(dateString);
      return _formatDateTime(date);
    } catch (e) {
      return dateString;
    }
  }

  // ---------------------------------------------------
  // MAIN BUILD
  // ---------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final scaleW = MediaQuery.of(context).size.width / 400;
    final scaleH = MediaQuery.of(context).size.height / 800;
    final accessLevel = context.watch<AccessLevelProvider>().accessLevel;

    final notes = widget.update.notes ?? "None";
    final cardColor = _getCardColor(context, accessLevel);
    final surfaceColor = _getCardSurfaceColor(context, accessLevel);
    final canInteract = accessLevel - 1 == widget.update.status;

    final loc = AppLocalizations.of(context);

    return Card(
      elevation: 4,
      color: cardColor,
      surfaceTintColor: surfaceColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12 * scaleW),
        side: BorderSide(
          color: canInteract
              ? Theme.of(context).colorScheme.primary
              : Colors.transparent,
          width: canInteract ? 2 : 1,
        ),
      ),
      margin: EdgeInsets.symmetric(vertical: 10 * scaleH),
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
                    widget.update.insertedBy,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 14 * scaleW,
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withAlpha(150),
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8 * scaleW,
                      vertical: 4 * scaleH,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor(context, accessLevel),
                      borderRadius: BorderRadius.circular(8 * scaleW),
                    ),
                    child: Text(
                      RankExtension.fromStatus(
                        widget.update.status,
                      ).outputName.toUpperCase(),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 12 * scaleW,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.surface,
                      ),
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
                  widget.update.name,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 18 * scaleW,
                    fontWeight: FontWeight.bold,
                    color: canInteract
                        ? Theme.of(context).colorScheme.onPrimaryContainer
                        : null,
                  ),
                ),
              ),

              SizedBox(height: 16 * scaleH),

              // -----------------------------------------------------------
              // CURRENT STAGE
              // -----------------------------------------------------------
              if (widget.currentStageName != null)
                _buildRow(
                  "Current Stage:",
                  widget.currentStageName!,
                  scale: scaleW,
                  canInteract: canInteract,
                  context: context,
                ),

              if (widget.currentStageName != null) SizedBox(height: 8 * scaleH),

              // -----------------------------------------------------------
              // EXPANDABLE NOTES (2-line limit with show more)
              // -----------------------------------------------------------
              Text(
                "Notes:",
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontSize: 14 * scaleW,
                  color: canInteract
                      ? Theme.of(context).colorScheme.onPrimaryContainer
                      : null,
                ),
              ),

              SizedBox(height: 4 * scaleH),

              LayoutBuilder(
                builder: (context, constraints) {
                  final textSpan = TextSpan(
                    text: notes,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontSize: 14 * scaleW,
                      color: canInteract
                          ? Theme.of(context).colorScheme.onPrimaryContainer
                          : null,
                    ),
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
                              ?.copyWith(
                                fontSize: 14 * scaleW,
                                color: canInteract
                                    ? Theme.of(
                                        context,
                                      ).colorScheme.onPrimaryContainer
                                    : null,
                              ),
                        ),
                      ),
                      if (exceedsTwoLines)
                        GestureDetector(
                          onTap: () => setState(
                            () => _expandedComments = !_expandedComments,
                          ),
                          child: Text(
                            _expandedComments
                                ? "Show less"
                                : (loc?.showMore ?? "Show more"),
                            style: TextStyle(
                              fontSize: 12 * scaleW,
                              color: canInteract
                                  ? Theme.of(context)
                                        .colorScheme
                                        .onPrimaryContainer
                                        .withValues(alpha: 0.8)
                                  : Colors.blue,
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
              if (widget.update.docs != null && widget.update.docs!.isNotEmpty)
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
                          backgroundColor: canInteract
                              ? Theme.of(context).colorScheme.primary
                              : widget.update.status == 4
                              ? Theme.of(context).colorScheme.tertiary
                              : Theme.of(context).colorScheme.secondary,
                          foregroundColor: canInteract
                              ? Theme.of(context).colorScheme.onPrimary
                              : widget.update.status == 4
                              ? Theme.of(context).colorScheme.onTertiary
                              : Theme.of(context).colorScheme.onSecondary,
                        ),
                      ),
                    ),
                  ],
                ),

              if (widget.update.docs != null && widget.update.docs!.isNotEmpty)
                SizedBox(height: 12 * scaleH),

              // -----------------------------------------------------------
              // BOTTOM TIMESTAMP BAR
              // -----------------------------------------------------------
              Container(
                padding: EdgeInsets.symmetric(vertical: 8 * scaleH),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: canInteract
                          ? Theme.of(context).colorScheme.onPrimaryContainer
                                .withValues(alpha: 0.3)
                          : Colors.black.withAlpha(50),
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
                          'Created: ${_formatDateString(widget.update.insertedAt.toString())}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                fontSize: 12 * scaleW,
                                color: canInteract
                                    ? Theme.of(context)
                                          .colorScheme
                                          .onPrimaryContainer
                                          .withAlpha(200)
                                    : Colors.black.withAlpha(150),
                              ),
                        ),
                        Text(
                          'by ${widget.update.insertedBy}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                fontSize: 11 * scaleW,
                                color: canInteract
                                    ? Theme.of(context)
                                          .colorScheme
                                          .onPrimaryContainer
                                          .withAlpha(180)
                                    : Colors.black.withAlpha(120),
                              ),
                        ),
                      ],
                    ),
                    if (widget.update.verifiedBy.isNotEmpty)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Verified: ${_formatDateTime(widget.update.verifiedAt)}',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  fontSize: 12 * scaleW,
                                  color: canInteract
                                      ? Theme.of(context)
                                            .colorScheme
                                            .onPrimaryContainer
                                            .withAlpha(200)
                                      : Colors.black.withAlpha(150),
                                ),
                          ),
                          Text(
                            'by ${widget.update.verifiedBy}',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  fontSize: 11 * scaleW,
                                  color: canInteract
                                      ? Theme.of(context)
                                            .colorScheme
                                            .onPrimaryContainer
                                            .withAlpha(180)
                                      : Colors.black.withAlpha(120),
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

  Color _getStatusColor(BuildContext context, int accessLevel) {
    final colorScheme = Theme.of(context).colorScheme;

    if (widget.update.status == 4) {
      return colorScheme.tertiary;
    }

    if (accessLevel - 1 == widget.update.status) {
      return colorScheme.primary;
    }

    return colorScheme.secondary;
  }

  Widget _buildRow(
    String label,
    String value, {
    required double scale,
    required bool canInteract,
    required BuildContext context,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.0 * scale),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14 * scale.clamp(0.85, 1.2),
                color: canInteract
                    ? Theme.of(context).colorScheme.onPrimaryContainer
                    : null,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14 * scale.clamp(0.85, 1.2),
                color: canInteract
                    ? Theme.of(
                        context,
                      ).colorScheme.onPrimaryContainer.withValues(alpha: 0.9)
                    : Colors.grey[800],
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
