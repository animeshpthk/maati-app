import 'package:app_villagertracker/components/add_meeting_form/documents_field.dart';
import 'package:app_villagertracker/components/add_meeting_form/photos_field.dart';
import 'package:app_villagertracker/components/docs_photos_preview.dart';
import 'package:app_villagertracker/l10n/app_localizations.dart';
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

  bool _expandedComments = false;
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

    // If access level is 4 (immutable), use tertiary container
    if (accessLevel == 4) {
      return colorScheme.tertiaryContainer.withOpacity(0.7);
    }

    // If current user can verify/edit this (accessLevel matches status), use primary container
    if (accessLevel == widget.plotv.status) {
      return colorScheme.primaryContainer;
    }

    // Default case - use secondary container
    return colorScheme.secondaryContainer;
  }

  Color _getCardSurfaceColor(BuildContext context, int accessLevel) {
    final colorScheme = Theme.of(context).colorScheme;

    // If access level is 4 (immutable), use tertiary fixed dim
    if (accessLevel == 4) {
      return colorScheme.tertiaryFixedDim.withOpacity(0.8);
    }

    // If current user can verify/edit this (accessLevel matches status), use primary fixed dim
    if (accessLevel == widget.plotv.status) {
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
      PlotVerificationVerification payload = PlotVerificationVerification(
        plotId: widget.plotId,
        verificationId: widget.plotv.verificationId,
        userId: widget.userId,
        comments: comments,
        status: approves ? 1 : -1,
      );
      logger.i(payload.toJson());
      final output = await SingletonApiClient.apiClient.verifyPlotVerification(
        payload,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(output.message.toString())));

      widget.refresh();
      Navigator.pop(context);
    } catch (err) {
      if (!mounted) return;

      logger.e(err, error: err);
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
  // EDIT FORM
  // ---------------------------------------------------
  Future<void> _openPlotVerificationEditForm() async {
    final formKey = GlobalKey<FormState>();
    String comments = "";
    String name = "";
    List<String> urls = [];
    List<String> urlsPics = [];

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
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        initialValue: widget.plotv.name,
                        decoration: const InputDecoration(
                          labelText: "Headline",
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
                      PhotosField(
                        allowGallery: false,
                        onChanged: (changedUrls) => {
                          setState(() {
                            urlsPics = changedUrls;
                          }),
                        },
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
                          if (formKey.currentState?.validate() ?? false) {
                            formKey.currentState!.save();
                            final action = PlotVerificationPayload(
                              userId: user!.userId,
                              docs: urls + urlsPics,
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
            ] else if (accessLevel == widget.plotv.status + 1) ...[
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

    final comments = widget.plotv.notes;
    final cardColor = _getCardColor(context, accessLevel);
    final surfaceColor = _getCardSurfaceColor(context, accessLevel);
    final loc = AppLocalizations.of(context);

    return Card(
      elevation: 4,
      color: cardColor,
      surfaceTintColor: surfaceColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12 * scaleW),
        side: BorderSide(
          color: accessLevel == widget.plotv.status
              ? Theme.of(context).colorScheme.primary
              : Colors.transparent,
          width: accessLevel == widget.plotv.status ? 2 : 1,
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
                    widget.plotv.insertedBy,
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
                        widget.plotv.status,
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
                  widget.plotv.name,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 18 * scaleW,
                    fontWeight: FontWeight.bold,
                    color: accessLevel == widget.plotv.status
                        ? Theme.of(context).colorScheme.onPrimaryContainer
                        : null,
                  ),
                ),
              ),

              SizedBox(height: 16 * scaleH),

              // -----------------------------------------------------------
              // CURRENT STAGE
              // -----------------------------------------------------------
              _buildRow(
                "Current Stage:",
                widget.plotv.currentStage,
                scale: scaleW,
                accessLevel: accessLevel,
              ),

              SizedBox(height: 8 * scaleH),

              // -----------------------------------------------------------
              // EXPANDABLE COMMENTS (2-line limit with show more)
              // -----------------------------------------------------------
              Text(
                "${loc?.comments ?? "Comments"}:",
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontSize: 14 * scaleW,
                  color: accessLevel == widget.plotv.status
                      ? Theme.of(context).colorScheme.onPrimaryContainer
                      : null,
                ),
              ),

              SizedBox(height: 4 * scaleH),

              LayoutBuilder(
                builder: (context, constraints) {
                  final textSpan = TextSpan(
                    text: comments,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontSize: 14 * scaleW,
                      color: accessLevel == widget.plotv.status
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
                          comments,
                          maxLines: _expandedComments ? null : 2,
                          overflow: _expandedComments
                              ? null
                              : TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                fontSize: 14 * scaleW,
                                color: accessLevel == widget.plotv.status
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
                            _expandedComments ? "Show less" : "Show more",
                            style: TextStyle(
                              fontSize: 12 * scaleW,
                              color: accessLevel == widget.plotv.status
                                  ? Theme.of(context)
                                        .colorScheme
                                        .onPrimaryContainer
                                        .withOpacity(0.8)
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
              if (widget.plotv.docs.isNotEmpty)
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
                          showModalBottomSheet(
                            context: context,
                            builder: (context) => DocumentPreviewBottomSheet(
                              showPhotos: false,
                              urls: widget.plotv.docs,
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accessLevel == widget.plotv.status
                              ? Theme.of(context).colorScheme.primary
                              : accessLevel == 4
                              ? Theme.of(context).colorScheme.tertiary
                              : Theme.of(context).colorScheme.secondary,
                          foregroundColor: accessLevel == widget.plotv.status
                              ? Theme.of(context).colorScheme.onPrimary
                              : accessLevel == 4
                              ? Theme.of(context).colorScheme.onTertiary
                              : Theme.of(context).colorScheme.onSecondary,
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
                      color: accessLevel == widget.plotv.status
                          ? Theme.of(
                              context,
                            ).colorScheme.onPrimaryContainer.withOpacity(0.3)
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
                          '${loc?.created ?? "Created"}: ${_formatDateString(widget.plotv.insertedAt)}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                fontSize: 12 * scaleW,
                                color: accessLevel == widget.plotv.status
                                    ? Theme.of(context)
                                          .colorScheme
                                          .onPrimaryContainer
                                          .withAlpha(200)
                                    : Colors.black.withAlpha(150),
                              ),
                        ),
                        Text(
                          'by ${widget.plotv.insertedBy}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                fontSize: 11 * scaleW,
                                color: accessLevel == widget.plotv.status
                                    ? Theme.of(context)
                                          .colorScheme
                                          .onPrimaryContainer
                                          .withAlpha(180)
                                    : Colors.black.withAlpha(120),
                              ),
                        ),
                      ],
                    ),
                    if (widget.plotv.verifiedBy.isNotEmpty)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${loc?.verified ?? "Verified"}: ${_formatDateTime(widget.plotv.verifiedAt)}',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  fontSize: 12 * scaleW,
                                  color: accessLevel == widget.plotv.status
                                      ? Theme.of(context)
                                            .colorScheme
                                            .onPrimaryContainer
                                            .withAlpha(200)
                                      : Colors.black.withAlpha(150),
                                ),
                          ),
                          Text(
                            'by ${widget.plotv.verifiedBy}',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  fontSize: 11 * scaleW,
                                  color: accessLevel == widget.plotv.status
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

    if (accessLevel == 4) {
      return colorScheme.tertiary;
    }

    if (accessLevel == widget.plotv.status) {
      return colorScheme.primary;
    }

    return colorScheme.secondary;
  }

  Widget _buildRow(
    String label,
    String value, {
    required double scale,
    required int accessLevel,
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
                color: accessLevel == widget.plotv.status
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
                color: accessLevel == widget.plotv.status
                    ? Theme.of(
                        context,
                      ).colorScheme.onPrimaryContainer.withOpacity(0.9)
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
