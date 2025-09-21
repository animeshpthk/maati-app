import 'dart:convert';

import 'package:app_villagertracker/models/meeting.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:logger/web.dart';

class AddMeetingForm extends StatefulWidget {
  final String villageId;
  final String heldBy;
  const AddMeetingForm({
    required this.villageId,
    required this.heldBy,
    super.key,
  });

  @override
  State<AddMeetingForm> createState() => _AddMeetingFormState();
}

class _AddMeetingFormState extends State<AddMeetingForm> {
  // A key for managing the form
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Variable to store the entered name
  String _venue = '';

  // // Variable to store the entered email
  String? _note;

  List<String> _attendees = [];

  final logger = Logger();
  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
    }
    Meeting meeting = Meeting.create(
      villageId: widget.villageId,
      attendees: _attendees,
      venue: _venue,
      time: DateTime.now(),
      heldBy: widget.heldBy,
      notes: _note,
    );
    logger.i(jsonEncode(meeting.toJson()));
    await SingletonApiClient.apiClient
        .insertMeeting(meeting)
        .then(
          (response) => {
            if (mounted)
              {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      "${response.message}, Meeting ID: ${response.result?.meetingId}",
                    ),
                  ),
                ),
                Navigator.pop(context),
              },
          },
        )
        .catchError((error) {
          if (error is DioException) {
            logger.e(error.toString(), error: error);
            if (mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(error.error.toString())));
            }
          } else {
            logger.e("Unexpected Error", error: error);
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Unexpected Error Occured.")),
              );
            }
          }
          throw error;
        });
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          TextFormField(
            decoration: InputDecoration(
              hintText: "Enter names of Attendees seperated by spaces",
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value!.isEmpty) {
                return 'Required';
              }
              return null;
            },
            onSaved: (value) {
              _attendees = value!.split(",");
            },
          ),
          TextFormField(
            decoration: InputDecoration(
              hintText: "Enter Venue",
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value!.isEmpty) {
                return 'Required';
              }
              return null;
            },
            onSaved: (value) {
              _venue = value!;
            },
          ),
          TextFormField(
            decoration: InputDecoration(
              hintText: "Enter note",
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              return null;
            },
            onSaved: (value) {
              _note = value == "" ? null : value;
            },
          ),
          ElevatedButton(onPressed: _submitForm, child: Text("Submit")),
        ],
      ),
    );
  }
}
