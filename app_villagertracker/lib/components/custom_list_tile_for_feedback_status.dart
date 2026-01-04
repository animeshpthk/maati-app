// feedback_widgets.dart
import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:app_villagertracker/models/status_history.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:app_villagertracker/models/feedback.dart' as fb;
import 'package:app_villagertracker/services/logger.dart';
import 'package:dio/dio.dart';

/// Compact tappable tile for FeedbackShort that navigates to details by id.
class FeedbackListTile extends StatelessWidget {
  final fb.FeedbackShort feedback;

  const FeedbackListTile({super.key, required this.feedback});

  @override
  Widget build(BuildContext context) {
    final timeAgo = _formatTimeAgo(feedback.insertedAt);
    final loc = AppLocalizations.of(context);

    return InkWell(
      onTap: () {
        // navigate passing only the id (Details screen will fetch full Feedback)
        context.push(
          '/feedback_details/${feedback.feedbackId}',
          extra: feedback.feedbackId,
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Card(
        elevation: 3,
        color: Theme.of(context).colorScheme.tertiaryContainer,
        margin: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(25.0, 25, 25, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // header: feedback type and inserted time
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    feedback.feedbackType.displayName(context),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.black.withValues(alpha: 0.6),
                    ),
                  ),
                  Text(
                    timeAgo,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.black.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // main comment
              Text(
                feedback.comments.isNotEmpty
                    ? feedback.comments
                    : "No comments",
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 20),

              // info rows
              _buildRow("Category:", feedback.type.displayName(context)),
              _buildRow("Name:", feedback.name),
              _buildRow("Mobile:", feedback.mobile),
              _buildRow(
                "Email:",
                feedback.email ?? loc?.notAvailable ?? "Not Available",
              ),
              const SizedBox(height: 10),

              const Divider(height: 10, color: Colors.white),
              const SizedBox(height: 5),

              // timestamp only
              Text(
                feedback.insertedAt.toString().substring(0, 16),
                style: const TextStyle(letterSpacing: 2),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTimeAgo(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inDays > 0) return "${diff.inDays} days ago";
    if (diff.inHours > 0) return "${diff.inHours} hours ago";
    if (diff.inMinutes > 0) return "${diff.inMinutes} minutes ago";
    return "Just now";
  }
}

Widget _buildRow(String label, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4.0),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 1,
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

/// Details screen that fetches full fb.Feedback using the feedbackId (FutureBuilder).
class FeedbackDetailsScreen extends StatelessWidget {
  final String feedbackId;
  const FeedbackDetailsScreen({super.key, required this.feedbackId});

  Future<fb.Feedback> _fetchFeedback() async {
    final logger = AppLogger();
    try {
      // TODO: Replace the mock below with your Retrofit call.
      // Example signature you might have in your retrofit client:
      // final response = await SingletonApiClient.apiClient.getFeedbackById(feedbackId);
      // return response.result!;
      //
      // Keep the TODO to mark where to wire Retrofit in.

      // Simulate network delay for now (remove once you use real call)
      await Future.delayed(const Duration(milliseconds: 600));

      // MOCK: create an example fb.Feedback — remove this block when using real API
      return fb.Feedback(
        feedbackId: feedbackId,
        feedbackType: fb.FeedbackType.feedback,
        type: fb.Type.village,
        name: "Example Name",
        mobile: "9999999999",
        email: "example@domain.com",
        villageId: "village-123",
        plotId: "plot-abc",
        comments: "Mock comments from the user about an issue.",
        docs: <String>[],
        currentStatus: 0,
        insertedAt: DateTime.now().subtract(const Duration(days: 2)),
        updatedAt: DateTime.now().subtract(const Duration(days: 1)),
        statusHistory: [
          StatusHistory(
            status: 0,
            comments: "Submitted",
            verifier: "",
            time: DateTime.now().subtract(const Duration(days: 2)),
          ),
          StatusHistory(
            status: 1,
            comments: "Assigned to officer",
            verifier: "verifier-1",
            time: DateTime.now().subtract(const Duration(days: 1)),
          ),
        ],
      );
    } catch (err) {
      logger.e("Error fetching feedback", error: err);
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
                  fbModel.feedbackType.displayName(context),
                ),
                _detailRow(
                  context,
                  "Category",
                  fbModel.type.displayName(context),
                ),
                _detailRow(context, "Name", fbModel.name),
                _detailRow(context, "Mobile", fbModel.mobile),
                _detailRow(
                  context,
                  "Email",
                  fbModel.email ?? loc?.notAvailable ?? "Not Available",
                ),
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
                  "Current Status",
                  fbModel.currentStatus.toString(),
                ),
                _detailRow(
                  context,
                  "Inserted At",
                  fbModel.insertedAt.toString(),
                ),
                _detailRow(context, "Updated At", fbModel.updatedAt.toString()),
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

/// Card-like tile for FeedbackStatusHistory — uses the exact model fields (status:int, comments, verifier, time).
class FeedbackStatusTile extends StatelessWidget {
  final StatusHistory history;
  const FeedbackStatusTile({super.key, required this.history});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Card(
      elevation: 2,
      color: Theme.of(context).colorScheme.secondaryContainer,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _statusRow(loc?.status ?? "Status", history.status.toString()),
            _statusRow(loc?.verifier ?? "Verifier", history.verifier),
            _statusRow(
              loc?.time ?? "Time",
              history.time.toString().substring(0, 16),
            ),
            const SizedBox(height: 10),
            Text(
              "${loc?.comments ?? "Comments"}:",
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              history.comments.isNotEmpty
                  ? history.comments
                  : loc?.notAvailable ?? "Not Available",
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text("$label:", style: const TextStyle(fontWeight: FontWeight.bold)),
          Flexible(child: Text(value)),
        ],
      ),
    );
  }
}
