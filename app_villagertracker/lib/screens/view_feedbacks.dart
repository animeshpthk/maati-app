import 'package:app_villagertracker/components/custom_list_tile_for_feedback.dart';
import 'package:app_villagertracker/models/feedback.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:flutter/material.dart';

class ViewFeedbackScreen extends StatefulWidget {
  final String villageId;
  const ViewFeedbackScreen({required this.villageId, super.key});

  @override
  State<ViewFeedbackScreen> createState() => _ViewFeedbackScreenState();
}

class _ViewFeedbackScreenState extends State<ViewFeedbackScreen> {
  AppLogger logger = AppLogger();
  Future<List<FeedbackShort>> _getFeedbacks() async {
    try {
      final response = await SingletonApiClient.apiClient.getFeedbacks(
        widget.villageId,
        null,
        null,
        null,
        null,
        null,
      );

      return response.result!.data;
    } catch (e, st) {
      logger.e("Failed to fetch feedbacks: $e", stackTrace: st);
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("View Feedbacks")),
      body: Padding(
        padding: EdgeInsets.all(30),
        child: FutureBuilder(
          future: _getFeedbacks(),
          builder: (c, s) {
            if (s.connectionState == ConnectionState.done && s.hasData) {
              return ListView.builder(
                itemCount: s.data!.length,
                itemBuilder: (a, b) {
                  return FeedbackListTile(feedback: s.data![b]);
                },
              );
            }
            return Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }
}
