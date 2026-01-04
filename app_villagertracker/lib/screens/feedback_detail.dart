// feedback_widgets.dart
import 'package:app_villagertracker/components/custom_list_tile_for_feedback_status.dart';
import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:app_villagertracker/models/user.dart';
import 'package:app_villagertracker/services/secure_storage.dart';
import 'package:flutter/material.dart';
import 'package:app_villagertracker/models/feedback.dart' as fb;
import 'package:app_villagertracker/services/api.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:dio/dio.dart';

/// Details screen that fetches full fb.Feedback using the feedbackId (FutureBuilder).
class FeedbackDetailsScreen extends StatelessWidget {
  final String feedbackId;
  const FeedbackDetailsScreen({super.key, required this.feedbackId});

  Future<fb.Feedback> _fetchFeedback() async {
    final logger = AppLogger();
    try {
      final response = await SingletonApiClient.apiClient.getFeedbackById(
        feedbackId,
      );

      try {
        // This is where the JSON deserialization happens
        final fbModel = response.result!.feedback;
        return fbModel;
      } catch (deserError, deserStack) {
        logger.e(
          "Error deserializing Feedback JSON",
          error: deserError,
          stackTrace: deserStack,
        );
        rethrow; // rethrow so FutureBuilder sees it
      }
    } catch (err, stack) {
      logger.e("Error fetching feedback", error: err, stackTrace: stack);
      if (err is DioException) {
        throw Exception(err.message ?? "Network error");
      }
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(loc?.feedbackDetails ?? "Feedback Details")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: FutureBuilder<fb.Feedback>(
          future: _fetchFeedback(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 70,
                      color: Colors.white.withValues(alpha: 0.3),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "Failed to load feedback",
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      snapshot.error.toString(),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              );
            }

            final fbModel = snapshot.data!;
            return ListView(
              children: [
                _detailRow(context, loc?.id ?? "ID", fbModel.feedbackId),
                _detailRow(
                  context,
                  loc?.feedbackType ?? "Feedback Type",
                  fbModel.feedbackType.displayName(context),
                ),
                _detailRow(
                  context,
                  loc?.type ?? "Type",
                  fbModel.type.displayName(context),
                ),
                _detailRow(context, loc?.name ?? "Name", fbModel.name),
                _detailRow(context, loc?.mobile ?? "Mobile", fbModel.mobile),
                _detailRow(
                  context,
                  loc?.email ?? "Email",
                  fbModel.email ?? loc?.notAvailable ?? "Not Available",
                ),
                _detailRow(
                  context,
                  loc?.villageId ?? "Village ID",
                  fbModel.villageId,
                ),
                _detailRow(
                  context,
                  "${loc?.plot ?? "Plot"} ${loc?.id ?? "ID"}",
                  fbModel.plotId ?? loc?.notAvailable ?? "Not Available",
                ),
                const SizedBox(height: 20),
                Text(
                  "${loc?.comments ?? "Comments"}:",
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  fbModel.comments.isNotEmpty
                      ? fbModel.comments
                      : loc?.notAvailable ?? "Not Available",
                ),
                const SizedBox(height: 20),
                Text(
                  loc?.statusHistory ?? "Status History",
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                if (fbModel.statusHistory.isNotEmpty)
                  ...fbModel.statusHistory.map(
                    (h) => FeedbackStatusTile(history: h),
                  )
                else
                  Text(
                    "No status updates yet",
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
                  ),
                const SizedBox(height: 24),
                _detailRow(
                  context,
                  loc?.currentStatus ?? "Current Status",
                  fbModel.currentStatus.toString(),
                ),
                _detailRow(
                  context,
                  loc?.created ?? "Created",
                  fbModel.insertedAt.toString(),
                ),
                _detailRow(
                  context,
                  loc?.verified ?? "Verified",
                  fbModel.updatedAt.toString(),
                ),

                SizedBox(height: 30),
                ElevatedButton(
                  child: Text(loc?.takeAction ?? "Take Action"),
                  onPressed: () {
                    _openFeedbackActionForm(context, feedbackId);
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _detailRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text("$label:", style: const TextStyle(fontWeight: FontWeight.bold)),
          Flexible(child: Text(value, textAlign: TextAlign.end)),
        ],
      ),
    );
  }
}

void _openFeedbackActionForm(BuildContext context, String feedbackId) async {
  final formKey = GlobalKey<FormState>();
  final TextEditingController commentsController = TextEditingController();
  final loc = AppLocalizations.of(context);
  int status = 1; // default status

  User? user = await AuthStorage.instance.getUser();

  if (context.mounted) {
    showModalBottomSheet(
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
                loc?.takeAction ?? "Take Action",
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 40),
              Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: commentsController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: loc?.comments ?? "Comments",
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) =>
                          val == null || val.isEmpty ? "Enter comments" : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      initialValue: status,
                      items: [
                        DropdownMenuItem(
                          value: -1,
                          child: Text(loc?.rejected ?? "Rejected"),
                        ),
                        DropdownMenuItem(
                          value: 1,
                          child: Text(loc?.approved ?? "Approved"),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) status = val;
                      },
                      decoration: const InputDecoration(
                        labelText: "Status",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () async {
                        if (formKey.currentState?.validate() ?? false) {
                          final action = fb.FeedbackAction(
                            userId: user!.userId,
                            comments: commentsController.text,
                            status: status,
                            verifier: user.name,
                          );

                          alogger.i(action.toJson());
                          try {
                            await SingletonApiClient.apiClient.updateFeedback(
                              action,
                              feedbackId,
                            );
                            if (context.mounted) {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Feedback action submitted!"),
                                ),
                              );
                            }
                          } catch (err) {
                            alogger.e(err, error: err);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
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
