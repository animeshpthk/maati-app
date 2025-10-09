import 'dart:ffi';
import 'dart:io';
import 'package:app_villagertracker/components/add_family_update_form/datetime_field.dart';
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
  List<File> galleryFiles = [];
  final List<TextEditingController> _controllers = [];

  @override
  void initState() {
    super.initState();
    // Initialize fields from existing meeting
    venue = widget.meeting.venue;
    notes = widget.meeting.notes;
    time = widget.meeting.time;
    final attendees = widget.meeting.attendees.isEmpty
        ? ['']
        : widget.meeting.attendees;
    _controllers.addAll(attendees.map((a) => TextEditingController(text: a)));
  }

  void _addField() => setState(() => _controllers.add(TextEditingController()));
  void _removeField(int index) {
    setState(() {
      _controllers[index].dispose();
      _controllers.removeAt(index);
    });
  }

  void _deletePhoto(int index) => setState(() {
    final updatedList = List<File>.from(galleryFiles);
    updatedList.removeAt(index);
    galleryFiles = updatedList;
  });

  Future<void> _getImage(ImageSource source) async {
    final pickedFile = await picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() => galleryFiles.add(File(pickedFile.path)));
    } else if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Nothing selected')));
    }
  }

  MeetingUpdate buildUpdate() {
    final newAttendees = _controllers
        .map((c) => c.text.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    final attendeesField = newAttendees.isEmpty ? null : newAttendees;

    final photosField = galleryFiles.isEmpty
        ? null
        : galleryFiles.map((file) {
            return "https://cdn.example/${file.path.substring(37)}";
          }).toList();

    return MeetingUpdate(
      heldBy: widget.authUserId,
      venue: venue == widget.meeting.venue ? null : venue,
      notes: notes == widget.meeting.notes ? null : notes,
      time: time == widget.meeting.time ? null : time,
      attendees: attendeesField,
      photos: photosField,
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
  void dispose() {
    for (var c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Attendees
          Column(
            spacing: 15,
            mainAxisSize: MainAxisSize.min,
            children: List.generate(_controllers.length, (index) {
              return Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _controllers[index],
                      decoration: InputDecoration(
                        labelText: "Attendee ${index + 1}",
                      ),
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? 'Required' : null,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.remove_circle, color: Colors.red),
                    onPressed: _controllers.length > 1
                        ? () => _removeField(index)
                        : null,
                  ),
                ],
              );
            }),
          ),
          SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _addField,
            icon: const Icon(Icons.add),
            label: const Text("Add Attendee"),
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
          DateTimeField(
            initialValue: time,
            onSaved: (value) => setState(() {
              time = value;
            }),
          ),

          const SizedBox(height: 20),

          // Photos
          Text("Add Photos"),
          IconButton.filled(
            icon: const Icon(Icons.add_a_photo),
            onPressed: () => _getImage(ImageSource.camera),
          ),
          if (galleryFiles.isNotEmpty)
            // Replace your Stack with this ListView.builder for galleryFiles
            SizedBox(
              height: 150,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: galleryFiles.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InkWell(
                      onTap: () {
                        // Show confirmation dialog before deleting
                        showDialog(
                          context: context,
                          builder: (context) {
                            return AlertDialog(
                              title: const Text("Delete Image"),
                              content: const Text(
                                "Are you sure you want to delete this image?",
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    _deletePhoto(index);
                                    Navigator.of(context).pop();
                                  },
                                  child: const Text(
                                    "Delete",
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  child: const Text("Cancel"),
                                ),
                              ],
                            );
                          },
                        );
                      },
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          galleryFiles[index],
                          width: 120,
                          height: 120,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

          const SizedBox(height: 20),

          ElevatedButton(onPressed: _submitForm, child: const Text("Save")),
        ],
      ),
    );
  }
}
