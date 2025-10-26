import 'package:app_villagertracker/main.dart';
import 'package:app_villagertracker/models/plot_verification.dart';
import 'package:app_villagertracker/screens/update_plot_verification.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:app_villagertracker/services/logger.dart';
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

      if (!context.mounted) return;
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

      if (!context.mounted) return;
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
    final titlePrefix = widget.homeId == null ? "Plot" : "Home"; // ✅ dynamic

    return Card(
      elevation: 3,
      color: Theme.of(context).colorScheme.tertiaryContainer,
      margin: const EdgeInsets.all(12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
            _buildRow("Current Stage:", widget.plotv.currentStage),
            _buildRow("Verification Name", widget.plotv.name),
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
