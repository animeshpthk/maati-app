import 'dart:convert';
import 'dart:io';

import 'package:app_villagertracker/components/add_meeting_form/attendees_field.dart';
import 'package:app_villagertracker/components/add_meeting_form/note_field.dart';
import 'package:app_villagertracker/components/add_meeting_form/photos_field.dart';
import 'package:app_villagertracker/components/add_meeting_form/venue_field.dart';
import 'package:app_villagertracker/models/meeting.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:logger/web.dart';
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

  final logger = Logger();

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
        time: DateTime.now(),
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
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                SizedBox(
                  height: 140,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      // Add Doc Button
                      InkWell(
                        onTap: pickDocs,
                        child: Container(
                          width: 120,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade400),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.upload_file,
                                  size: 40,
                                  color: Colors.blueAccent,
                                ),
                                SizedBox(height: 8),
                                Text("Add Doc"),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 8),

                      // Existing Docs
                      ...pickedDocs.map((doc) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: InkWell(
                            onTap: () {
                              // Confirm delete
                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text("Delete Document"),
                                  content: Text("Delete ${doc.name}?"),
                                  actions: [
                                    TextButton(
                                      onPressed: () {
                                        final newList = List<PlatformFile>.from(
                                          pickedDocs,
                                        );
                                        newList.remove(doc);
                                        setState(() => pickedDocs = newList);
                                        Navigator.of(context).pop();
                                      },
                                      child: const Text(
                                        "Delete",
                                        style: TextStyle(color: Colors.red),
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(context).pop(),
                                      child: const Text("Cancel"),
                                    ),
                                  ],
                                ),
                              );
                            },
                            child: Container(
                              width: 120,
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey.shade400),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.description, size: 40),
                                  const SizedBox(height: 8),
                                  Text(
                                    doc.name,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),

            ElevatedButton(onPressed: _submitForm, child: Text("Submit")),
          ],
        ),
      ),
    );
  }

  // Pick documents function
  Future<void> pickDocs() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'docx'],
      allowMultiple: true,
    );

    if (result != null) {
      setState(() {
        pickedDocs = [...pickedDocs, ...result.files];
      });
    } else if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No documents selected')));
    }
  }

  Future getImage(ImageSource img) async {
    // pick image from gallary
    final pickedFile = await picker.pickImage(source: img);
    // store it in a valid variable
    XFile? xfilePick = pickedFile;
    setState(() {
      if (xfilePick != null) {
        // store that in global variable galleryFile in the form of File
        setState(() {
          galleryFiles = [...galleryFiles, File(pickedFile!.path)];
        });
        logger.i(galleryFiles);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          // is this context <<<
          const SnackBar(content: Text('Nothing is selected')),
        );
      }
    });
  }

  Future<void> _pickDateTime(BuildContext context) async {
    final now = DateTime.now();

    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime ?? now,
      firstDate: now, // 🔒 no dates before now
      lastDate: DateTime(2100),
    );

    if (pickedDate == null) return;

    if (context.mounted) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_selectedDateTime ?? now),
      );

      if (pickedTime == null) return;

      final newDateTime = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      );

      // extra safety check (in case user picks today's date but an earlier time)
      if (context.mounted) {
        if (newDateTime.isBefore(now)) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Please select a future time")),
          );
          return;
        }
      }

      setState(() {
        _selectedDateTime = newDateTime;
      });
    }
  }
}
