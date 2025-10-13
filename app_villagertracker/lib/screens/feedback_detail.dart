// feedback_widgets.dart
import 'package:app_villagertracker/components/custom_list_tile_for_feedback_status.dart';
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
    return Scaffold(
      appBar: AppBar(title: const Text("Feedback Details")),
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
                _detailRow(context, "Feedback ID", fbModel.feedbackId),
                _detailRow(
                  context,
                  "Feedback Type",
                  fbModel.feedbackType.displayName,
                ),
                _detailRow(context, "Category", fbModel.type.displayName),
                _detailRow(context, "Name", fbModel.name),
                _detailRow(context, "Mobile", fbModel.mobile),
                _detailRow(context, "Email", fbModel.email),
                _detailRow(context, "Village ID", fbModel.villageId),
                _detailRow(context, "Plot ID", fbModel.plotId ?? "Invalid"),
                const SizedBox(height: 20),
                Text(
                  "Comments:",
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  fbModel.comments.isNotEmpty
                      ? fbModel.comments
                      : "No comments provided",
                ),
                const SizedBox(height: 20),
                Text(
                  "Status History",
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                if (fbModel.statusHistory.isNotEmpty)
                  ...fbModel.statusHistory
                      .map((h) => FeedbackStatusTile(history: h))
                      .toList()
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
                  "Current Status",
                  fbModel.currentStatus.toString(),
                ),
                _detailRow(
                  context,
                  "Inserted At",
                  fbModel.insertedAt.toString(),
                ),
                _detailRow(context, "Updated At", fbModel.updatedAt.toString()),

                SizedBox(height: 30),
                ElevatedButton(
                  child: Text("Take Action"),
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
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Flexible(child: Text(value, textAlign: TextAlign.end)),
        ],
      ),
    );
  }
}

void _openFeedbackActionForm(BuildContext context, String feedbackId) async {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _commentsController = TextEditingController();
  int _status = 1; // default status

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
                "Submit Feedback Action",
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 40),
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _commentsController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: "Comments",
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) =>
                          val == null || val.isEmpty ? "Enter comments" : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      initialValue: _status,
                      items: const [
                        DropdownMenuItem(value: -1, child: Text("Rejected")),
                        DropdownMenuItem(value: 1, child: Text("Approved")),
                      ],
                      onChanged: (val) {
                        if (val != null) _status = val;
                      },
                      decoration: const InputDecoration(
                        labelText: "Status",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () async {
                        if (_formKey.currentState?.validate() ?? false) {
                          final action = fb.FeedbackAction(
                            userId: user!.userId,
                            comments: _commentsController.text,
                            status: _status,
                          );

                          try {
                            await SingletonApiClient.apiClient.updateFeedback(
                              action,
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
