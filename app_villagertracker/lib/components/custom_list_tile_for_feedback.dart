import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:app_villagertracker/models/feedback.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class FeedbackListTile extends StatefulWidget {
  final FeedbackShort feedback;
  final VoidCallback? refresh;

  const FeedbackListTile({super.key, required this.feedback, this.refresh});

  @override
  State<FeedbackListTile> createState() => _FeedbackListTileState();
}

class _FeedbackListTileState extends State<FeedbackListTile> {
  bool _expandedComments = false;

  // ---------------------------------------------------
  // COLOR SCHEME HELPER
  // ---------------------------------------------------
  Color _getCardColor(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // Use different colors based on feedback type
    switch (widget.feedback.feedbackType) {
      case FeedbackType.complaint:
        return colorScheme.errorContainer.withValues(alpha: 0.7);
      case FeedbackType.feedback:
      default:
        return colorScheme.secondaryContainer.withValues(alpha: 0.7);
    }
  }

  Color _getCardSurfaceColor(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    switch (widget.feedback.feedbackType) {
      case FeedbackType.complaint:
        return colorScheme.errorContainer.withValues(alpha: 0.8);
      case FeedbackType.feedback:
      default:
        return colorScheme.secondaryFixedDim.withValues(alpha: 0.8);
    }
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
  // TIME AGO FORMATTING
  // ---------------------------------------------------
  String _formatTimeAgo(BuildContext context) {
    final dateTime = widget.feedback.insertedAt;
    final diff = DateTime.now().difference(dateTime);
    final loc = AppLocalizations.of(context);

    if (diff.inDays > 0) {
      return "${diff.inDays} ${loc?.daysAgo ?? 'days ago'}";
    }
    if (diff.inHours > 0) {
      return "${diff.inHours} ${loc?.hoursAgo ?? 'hours ago'}";
    }
    return loc?.justNow ?? "Just now";
  }

  // ---------------------------------------------------
  // OPTIONS BOTTOM SHEET (if needed in future)
  // ---------------------------------------------------
  void _showOptionsSheet(double scaleW) {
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
            ListTile(
              leading: Icon(Icons.info_outline, size: iconSize),
              title: Text("View Details", style: textStyle),
              onTap: () {
                Navigator.pop(context);
                context.push('/feedback_details/${widget.feedback.feedbackId}');
              },
            ),
            ListTile(
              leading: Icon(Icons.share, size: iconSize),
              title: Text("Share", style: textStyle),
              onTap: () {
                Navigator.pop(context);
                // Implement share functionality
              },
            ),
            const Divider(),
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
  // INFO ROW HELPER
  // ---------------------------------------------------
  Widget _buildInfoRow(
    String label,
    String value,
    double scaleW,
    BuildContext context, {
    bool isEmail = false,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final isComplaint = widget.feedback.feedbackType == FeedbackType.complaint;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4 * scaleW),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              "$label:",
              style: TextStyle(
                fontSize: 14 * scaleW,
                fontWeight: FontWeight.w600,
                color: isComplaint
                    ? colorScheme.onErrorContainer
                    : colorScheme.onSecondaryContainer,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14 * scaleW,
                color: isComplaint
                    ? colorScheme.onErrorContainer.withAlpha(200)
                    : colorScheme.onSecondaryContainer.withAlpha(200),
              ),
            ),
          ),
        ],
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
    final loc = AppLocalizations.of(context);

    final cardColor = _getCardColor(context);
    final surfaceColor = _getCardSurfaceColor(context);
    final timeAgo = _formatTimeAgo(context);
    final isComplaint = widget.feedback.feedbackType == FeedbackType.complaint;
    final colorScheme = Theme.of(context).colorScheme;

    final comments = widget.feedback.comments.isNotEmpty
        ? widget.feedback.comments
        : loc?.notAvailable ?? "Not Available";

    return Card(
      elevation: 4,
      color: cardColor,
      surfaceTintColor: surfaceColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12 * scaleW),
        side: BorderSide(
          color: isComplaint ? colorScheme.error : colorScheme.secondary,
          width: 1.5,
        ),
      ),
      margin: EdgeInsets.symmetric(vertical: 10 * scaleH),
      child: InkWell(
        onTap: () {
          context.push('/feedback_details/${widget.feedback.feedbackId}');
        },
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
              // TOP BAR (Type left, Time Ago right)
              // -----------------------------------------------------------
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12 * scaleW,
                      vertical: 6 * scaleH,
                    ),
                    decoration: BoxDecoration(
                      color: isComplaint
                          ? colorScheme.error
                          : colorScheme.secondary,
                      borderRadius: BorderRadius.circular(20 * scaleW),
                    ),
                    child: Text(
                      widget.feedback.feedbackType
                          .displayName(context)
                          .toUpperCase(),
                      style: TextStyle(
                        fontSize: 12 * scaleW,
                        fontWeight: FontWeight.bold,
                        color: isComplaint
                            ? colorScheme.onError
                            : colorScheme.onSecondary,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  Text(
                    timeAgo,
                    style: TextStyle(
                      fontSize: 13 * scaleW,
                      color: isComplaint
                          ? colorScheme.onErrorContainer.withAlpha(180)
                          : colorScheme.onSecondaryContainer.withAlpha(180),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 16 * scaleH),

              // -----------------------------------------------------------
              // EXPANDABLE COMMENTS
              // -----------------------------------------------------------
              LayoutBuilder(
                builder: (context, constraints) {
                  final textSpan = TextSpan(
                    text: comments,
                    style: TextStyle(
                      fontSize: 15 * scaleW,
                      color: isComplaint
                          ? colorScheme.onErrorContainer
                          : colorScheme.onSecondaryContainer,
                      height: 1.4,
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
                          style: TextStyle(
                            fontSize: 15 * scaleW,
                            color: isComplaint
                                ? colorScheme.onErrorContainer
                                : colorScheme.onSecondaryContainer,
                            height: 1.4,
                          ),
                        ),
                      ),
                      if (exceedsTwoLines)
                        GestureDetector(
                          onTap: () => setState(
                            () => _expandedComments = !_expandedComments,
                          ),
                          child: Padding(
                            padding: EdgeInsets.only(top: 4 * scaleH),
                            child: Text(
                              _expandedComments
                                  ? loc?.showLess ?? "Show less"
                                  : loc?.showMore ?? "Show more",
                              style: TextStyle(
                                fontSize: 13 * scaleW,
                                color: isComplaint
                                    ? colorScheme.error
                                    : colorScheme.secondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),

              SizedBox(height: 20 * scaleH),

              // -----------------------------------------------------------
              // INFO ROWS
              // -----------------------------------------------------------
              _buildInfoRow(
                loc?.type ?? "Type",
                widget.feedback.type.displayName(context),
                scaleW,
                context,
              ),
              _buildInfoRow(
                loc?.name ?? "Name",
                widget.feedback.name,
                scaleW,
                context,
              ),
              _buildInfoRow(
                loc?.mobile ?? "Mobile",
                widget.feedback.mobile,
                scaleW,
                context,
              ),
              _buildInfoRow(
                loc?.email ?? "Email",
                widget.feedback.email ?? loc?.notAvailable ?? "Not Available",
                scaleW,
                context,
                isEmail: true,
              ),

              SizedBox(height: 16 * scaleH),

              // -----------------------------------------------------------
              // BOTTOM TIMESTAMP BAR
              // -----------------------------------------------------------
              Container(
                padding: EdgeInsets.symmetric(vertical: 10 * scaleH),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: isComplaint
                          ? colorScheme.onErrorContainer.withValues(alpha: 0.3)
                          : colorScheme.onSecondaryContainer.withValues(
                              alpha: 0.3,
                            ),
                      width: 1,
                    ),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${loc?.created ?? "Created"}:',
                                style: TextStyle(
                                  fontSize: 11 * scaleW,
                                  color: isComplaint
                                      ? colorScheme.onErrorContainer.withAlpha(
                                          150,
                                        )
                                      : colorScheme.onSecondaryContainer
                                            .withAlpha(150),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              SizedBox(height: 2 * scaleH),
                              Text(
                                _formatDateString(
                                  widget.feedback.insertedAt.toString(),
                                ),
                                style: TextStyle(
                                  fontSize: 13 * scaleW,
                                  color: isComplaint
                                      ? colorScheme.onErrorContainer
                                      : colorScheme.onSecondaryContainer,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '${loc?.verified ?? "Verified"}:',
                                style: TextStyle(
                                  fontSize: 11 * scaleW,
                                  color: isComplaint
                                      ? colorScheme.onErrorContainer.withAlpha(
                                          150,
                                        )
                                      : colorScheme.onSecondaryContainer
                                            .withAlpha(150),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              SizedBox(height: 2 * scaleH),
                              Text(
                                _formatDateString(
                                  widget.feedback.updatedAt.toString(),
                                ),
                                style: TextStyle(
                                  fontSize: 13 * scaleW,
                                  color: isComplaint
                                      ? colorScheme.onErrorContainer
                                      : colorScheme.onSecondaryContainer,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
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
}
