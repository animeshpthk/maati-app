import 'dart:convert';

import 'package:app_villagertracker/components/custom_list_tile_for_meetings.dart';
import 'package:app_villagertracker/models/api_response.dart';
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
        .catchError((obj) {
          switch (obj.runtimeType) {
            case DioException:
              // Here's the sample to get the failed response error code and message
              final res = (obj as DioException).response;
              logger.e(
                'Got error : ${res!.statusCode} -> ${res.statusMessage}',
              );
              setState(() {
                isLoading = false;
              });
              setState(() {
                errorPresent = true;
              });
              if (mounted) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(res.data['message'])));
              }
              break;
            default:
              break;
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
    }
    return Scaffold(
      appBar: AppBar(title: Text("Meetings")),
      body: ListView.builder(
        itemCount: response.length,
        itemBuilder: (BuildContext context, int index) {
          return CustomListTileForMeetings(meeting: response[index]);
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: Icon(Icons.add),
      ),
    );
  }
}
