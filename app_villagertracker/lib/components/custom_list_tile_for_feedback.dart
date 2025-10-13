import 'package:app_villagertracker/models/feedback.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class FeedbackListTile extends StatelessWidget {
  final FeedbackShort feedback;

  const FeedbackListTile({super.key, required this.feedback});

  @override
  Widget build(BuildContext context) {
    final timeAgo = _formatTimeAgo(feedback.insertedAt);

    return InkWell(
      onTap: () {
        context.push('/feedback_details/${feedback.feedbackId}');
      },
      borderRadius: BorderRadius.circular(12),
      child: Card(
        elevation: 3,
        color: Theme.of(context).colorScheme.tertiaryContainer,
        margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(25.0, 25, 25, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // --- Header ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    feedback.feedbackType.displayName,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                  Text(
                    timeAgo,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // --- Main Comment ---
              Text(
                feedback.comments.isNotEmpty
                    ? feedback.comments
                    : "No comments provided",
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 20),

              // --- Info Rows ---
              _buildRow("Type:", feedback.type.displayName),
              _buildRow("Name:", feedback.name),
              _buildRow("Mobile:", feedback.mobile),
              _buildRow("Email:", feedback.email),
              const SizedBox(height: 10),

              const Divider(height: 10, color: Colors.white),
              const SizedBox(height: 5),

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
