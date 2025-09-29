import 'package:app_villagertracker/models/plot_verification.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:flutter/material.dart';

class CustomListTileForPlotVerifications extends StatefulWidget {
  final PlotVerification plotv;
  final String userId;
  final VoidCallback refresh;
  //final void Function(PlotVerification, int) onMemberEdit;

  const CustomListTileForPlotVerifications({
    required this.plotv,
    required this.userId,
    required this.refresh,
    //required this.onMemberEdit,
    super.key,
  });

  @override
  State<CustomListTileForPlotVerifications> createState() =>
      _CustomListTileForPlotVerificationsState();
}

class _CustomListTileForPlotVerificationsState
    extends State<CustomListTileForPlotVerifications> {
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
                      "Verification Stage ${widget.plotv.status}",
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () {},
                      label: Text("Edit"),
                      icon: Icon(Icons.edit),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.tertiary,
                        foregroundColor: Theme.of(
                          context,
                        ).colorScheme.onTertiary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Always visible rows
                _buildRow("Current Stage:", widget.plotv.currentStage),
                _buildRow("Verification Name", widget.plotv.name.toString()),
                _buildRow(
                  "Verification Docs:",
                  widget.plotv.docs.isEmpty
                      ? "No Docs"
                      : widget.plotv.docs.toString(),
                ),
                _buildRow("Inserted By:", widget.plotv.insertedBy),
                const SizedBox(height: 12),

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
                              //_verifyAlertBox(true);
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
                              //_verifyAlertBox(false);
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

  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();
  //  void _verifyAlertBox(bool approves) {
  //    showDialog(
  //      context: context,
  //      builder: (context) {
  //        return AlertDialog(
  //          title: Text("Enter ${approves ? "Approval" : "Denial"} Message"),
  //          content: Form(
  //            key: _formKey,
  //            child: TextFormField(
  //              controller: _controller,
  //              decoration: InputDecoration(
  //                hintText: "Enter ${approves ? "Approval" : "Denial"} Message",
  //              ),
  //              validator: (value) {
  //                if (value == null || value.isEmpty) return "Required";
  //                return null;
  //              },
  //            ),
  //          ),
  //          actions: [
  //            TextButton(
  //              onPressed: () {
  //                Navigator.pop(context);
  //              },
  //              child: Text("Cancel"),
  //            ),
  //            ElevatedButton(
  //              onPressed: () async {
  //                if (!_formKey.currentState!.validate()) return;
  //
  //                final comments = _controller.text;
  //
  //                try {
  //                  final output = await SingletonApiClient.apiClient
  //                      .verifyPlotVerification(
  //                        PlotVerificationVerifyPayload(
  //                          type: "family",
  //                          userId: widget.userId,
  //                          updateId: widget.update.updateId,
  //                          comments: comments,
  //                          familyId: widget.familyId,
  //                          status: approves ? 1 : -1,
  //                        ),
  //                      );
  //
  //                  if (!context.mounted) return; // <-- SAFETY CHECK
  //
  //                  ScaffoldMessenger.of(context).showSnackBar(
  //                    SnackBar(content: Text(output.message.toString())),
  //                  );
  //
  //                  widget.refresh(); // call parent refresh
  //                  Navigator.pop(context); // close dialog
  //                } catch (error) {
  //                  if (!context.mounted) return; // <-- SAFETY CHECK
  //                  ScaffoldMessenger.of(
  //                    context,
  //                  ).showSnackBar(SnackBar(content: Text("Error: $error")));
  //                } finally {}
  //              },
  //              child: Text("Submit"),
  //            ),
  //          ],
  //        );
  //      },
  //    );
  //  }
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
