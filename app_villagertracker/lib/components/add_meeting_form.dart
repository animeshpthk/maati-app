import 'dart:convert';
import 'dart:io';

import 'package:app_villagertracker/components/add_meeting_form/attendees_field.dart';
import 'package:app_villagertracker/components/add_meeting_form/datetime_field.dart';
import 'package:app_villagertracker/components/add_meeting_form/documents_field.dart';
import 'package:app_villagertracker/components/add_meeting_form/note_field.dart';
import 'package:app_villagertracker/components/add_meeting_form/photos_field.dart';
import 'package:app_villagertracker/components/add_meeting_form/venue_field.dart';
import 'package:app_villagertracker/models/meeting.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:image_picker/image_picker.dart';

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
  List<File> galleryFiles = <File>[];
  final picker = ImagePicker();
  DateTime? _selectedDateTime;

  AppLogger logger = AppLogger();

  // Store controllers for dynamic fields
  final List<TextEditingController> _controllers = [TextEditingController()];
  // Store picked documents
  List<PlatformFile> pickedDocs = [];

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      setState(() {
        _attendees = _controllers
            .map((controller) => controller.text.trim())
            .toList();
      });
      List<String> images = [];
      galleryFiles.forEach((file) {
        images.add("https://cdn.example/${file.path.toString().substring(37)}");
      });
      logger.i(images);
      final docsField = pickedDocs.isEmpty
          ? null
          : pickedDocs.map((file) {
              final trimmedPath = file.path!.substring(
                file.path!.lastIndexOf('/') + 1,
              );
              return "https://cdn.example/$trimmedPath";
            }).toList();
      logger.i(docsField);

      Meeting meeting = Meeting.create(
        villageId: widget.villageId,
        attendees: _attendees,
        venue: _venue,
        time: _selectedDateTime ?? DateTime.now(),
        heldBy: widget.heldBy,
        notes: _note,
        photos: images.isEmpty ? null : images,
        docs: docsField,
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
  }

  @override
  void dispose() {
    // Clean up all controllers
    for (var c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            AttendeesField(
              controllers: _controllers,
              onChanged: (attendees) => setState(() {
                _attendees = attendees;
              }),
            ),
            Divider(),
            VenueField(onSaved: (value) => _venue = value),
            NoteField(
              onSaved: (value) => _note = value?.trim() == "" ? null : value,
            ),
            DateTimeField(
              onSaved: (value) => setState(() {
                _selectedDateTime = value;
              }),
            ),
            Divider(),
            Text("Add Photos"),
            PhotosField(
              picker: picker,
              onChanged: (photos) => setState(() {
                galleryFiles = photos;
              }),
            ),
            Divider(),
            Text("Add Documents"),
            DocumentsField(
              onChanged: (docs) => setState(() {
                pickedDocs = docs;
              }),
            ),

            ElevatedButton(onPressed: _submitForm, child: Text("Submit")),
          ],
        ),
      ),
    );
  }
}
