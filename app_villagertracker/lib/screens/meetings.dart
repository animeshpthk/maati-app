import 'package:app_villagertracker/components/custom_list_tile_for_meetings.dart';
import 'package:app_villagertracker/models/meeting.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:logger/web.dart';

class MeetingScreen extends StatefulWidget {
  const MeetingScreen({super.key});

  @override
  State<MeetingScreen> createState() => _MeetingScreenState();
}

class _MeetingScreenState extends State<MeetingScreen> {
  late List<Meeting> response = <Meeting>[];
  bool isLoading = true;
  bool errorPresent = false;
  final logger = Logger();
  void getResponse() async {
    setState(() {
      isLoading = true;
      errorPresent = false;
    });
    await SingletonApiClient.apiClient
        .getMeetingsByVillageId("VILL001")
        .then((value) {
          setState(() {
            response = value.result!.toList();
          });
          setState(() {
            isLoading = false;
          });
          value.result!.toList().forEach((meet) => logger.i(meet.heldBy));
          if (mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(value.message.toString())));
          }
        })
        .catchError((error) {
          setState(() {
            isLoading = false;
            errorPresent = true;
          });
          if (error is DioException) {
            logger.e(error.error.toString(), error: error);
            if (mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(error.error.toString())));
            }
          } else {
            if (mounted) {
              logger.e(error: error, "Unknown Error");
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("An Unexpected Exception Occured")),
              );
            }
          }
        });
  }

  @override
  void initState() {
    super.initState();
    getResponse();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text("Meetings")),
        body: Center(child: CircularProgressIndicator()),
      );
    } else if (errorPresent) {
      return Scaffold(
        appBar: AppBar(title: Text("Meetings")),
        body: Center(
          child: Icon(
            Icons.warning,
            size: 200,
            color: Theme.of(
              context,
            ).colorScheme.onSurface.withValues(alpha: 0.15),
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text("Meetings")),
      body: ListView.separated(
        itemCount: response.length,
        itemBuilder: (BuildContext context, int index) {
          return CustomListTileForMeetings(meeting: response[index]);
        },
        separatorBuilder: (BuildContext context, int index) {
          return SizedBox(height: 10);
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.pushNamed(context, '/add_meeting');
          getResponse();
        },
        child: Icon(Icons.add),
      ),
    );
  }
}
