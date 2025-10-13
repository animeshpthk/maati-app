import 'package:app_villagertracker/components/add_meeting_form/attendees_field.dart';
import 'package:app_villagertracker/components/add_meeting_form/datetime_field.dart';
import 'package:app_villagertracker/components/add_meeting_form/documents_field.dart';
import 'package:app_villagertracker/components/add_meeting_form/photos_field.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:app_villagertracker/models/meeting.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:app_villagertracker/services/logger.dart';

class EditMeetingForm extends StatefulWidget {
  final Meeting meeting;
  final String authUserId;

  const EditMeetingForm({
    super.key,
    required this.meeting,
    required this.authUserId,
  });

  @override
  State<EditMeetingForm> createState() => _EditMeetingFormState();
}

class _EditMeetingFormState extends State<EditMeetingForm> {
  final _formKey = GlobalKey<FormState>();
  AppLogger logger = AppLogger();
  final picker = ImagePicker();

  String? venue;
  String? notes;
  DateTime? time;
  List<String> galleryFiles = [];
  List<String> docsFiles = [];
  List<String> attendees = [];

  @override
  void initState() {
    super.initState();
    // Initialize fields from existing meeting
    venue = widget.meeting.venue;
    notes = widget.meeting.notes;
    time = widget.meeting.time;
    galleryFiles = widget.meeting.photos ?? [];
    docsFiles = widget.meeting.docs ?? [];
    attendees = widget.meeting.attendees ?? [];
  }

  MeetingUpdate buildUpdate() {
    return MeetingUpdate(
      heldBy: widget.authUserId,
      venue: venue == widget.meeting.venue ? null : venue,
      notes: notes == widget.meeting.notes ? null : notes,
      time: time == widget.meeting.time ? null : time,
      attendees: attendees,
      photos: galleryFiles == widget.meeting.photos ? null : galleryFiles,
      docs: null,
    );
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      final update = buildUpdate();

      await SingletonApiClient.apiClient
          .updateMeeting(widget.meeting.meetingId!, update)
          .then((resp) {
            if (mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(resp.message.toString())));
              Navigator.pop(context);
            }
          })
          .catchError((error) {
            logger.e(error);
            if (error is DioException) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Failed to update meeting: ${error.error.toString()}',
                    ),
                  ),
                );
              }
            } else {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed to update meeting: $error')),
                );
              }
            }
          });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        children: [
          // Attendees
          AttendeesField(
            initialValue: attendees,
            onChanged: (value) {
              setState(() {
                attendees = value;
              });
            },
          ),

          SizedBox(height: 20),
          // Venue
          TextFormField(
            initialValue: venue,
            decoration: const InputDecoration(labelText: "Venue"),
            validator: (v) => v == null || v.isEmpty ? 'Required' : null,
            onChanged: (v) => venue = v,
          ),

          SizedBox(height: 20),
          // Notes
          TextFormField(
            initialValue: notes,
            decoration: const InputDecoration(labelText: "Notes"),
            onChanged: (v) => notes = v,
          ),

          SizedBox(height: 20),
          // Time (can replace with date picker)
          Column(
            children: [
              DateTimeField(
                initialValue: time,
                onSaved: (value) => setState(() {
                  time = value;
                }),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Photos
          Text("Add Photos"),
          PhotosField(
            picker: picker,
            onChanged: (updatedList) {
              setState(() {
                galleryFiles = updatedList;
              });
            },
            initialValue: widget.meeting.photos,
          ),
          const SizedBox(height: 20),

          // Photos
          Text("Add Photos"),
          DocumentsField(
            onChanged: (updatedList) {
              setState(() {
                docsFiles = updatedList;
              });
            },
            initialValue: widget.meeting.docs,
          ),

          const SizedBox(height: 20),

          ElevatedButton(onPressed: _submitForm, child: const Text("Save")),
        ],
      ),
    );
  }
}
