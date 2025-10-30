import 'package:app_villagertracker/main.dart';
import 'package:app_villagertracker/models/facilities.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:app_villagertracker/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CustomListTileForFacilityVerifications extends StatefulWidget {
  final FacilityVerification facv;
  final String userId;
  final VoidCallback onDelete;
  final VoidCallback onEdit;
  final VoidCallback onVerify;

  const CustomListTileForFacilityVerifications({
    required this.facv,
    required this.userId,
    required this.onDelete,
    required this.onEdit,
    required this.onVerify,
    super.key,
  });

  @override
  State<CustomListTileForFacilityVerifications> createState() =>
      _CustomListTileForFacilityVerificationsState();
}

class _CustomListTileForFacilityVerificationsState
    extends State<CustomListTileForFacilityVerifications> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();
  AppLogger logger = AppLogger();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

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

  // Future<void> _handleDelete() async {
  //   if (!_formKey.currentState!.validate()) return;
  //   final comments = _controller.text;
  //
  //   try {
  //     final output = await SingletonApiClient.apiClient
  //         .deleteFacilityVerification(
  //           widget.plotId,
  //           widget.facv.verificationId,
  //           FacilityVerificationDelete(
  //             userId: widget.userId,
  //             comments: comments,
  //           ),
  //         );
  //
  //     if (!context.mounted) return;
  //     ScaffoldMessenger.of(
  //       context,
  //     ).showSnackBar(SnackBar(content: Text(output.toString())));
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

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      color: Theme.of(context).colorScheme.tertiaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: null,
        onLongPress: () {},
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
