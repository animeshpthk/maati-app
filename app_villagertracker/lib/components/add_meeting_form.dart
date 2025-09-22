import 'dart:convert';
import 'dart:io';

import 'package:app_villagertracker/models/meeting.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:dio/dio.dart';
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

  final logger = Logger();
  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
    }
    List<String> images = [];
    galleryFiles.forEach((file) {
      images.add("https://cdn.example/${file.path.toString().substring(37)}");
    });

    Meeting meeting = Meeting.create(
      villageId: widget.villageId,
      attendees: _attendees,
      venue: _venue,
      time: DateTime.now(),
      heldBy: widget.heldBy,
      notes: _note,
      photos: images,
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
              hintText: "Enter names of Attendees seperated by commas",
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
          Divider(),
          Text("Add Photos"),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              IconButton.filled(
                icon: Icon(Icons.add_a_photo),
                style: IconButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadiusGeometry.all(Radius.circular(10)),
                  ),
                ),
                onPressed: () {
                  _showPicker(context: context);
                },
              ),
              if (galleryFiles.isNotEmpty) Divider(),
              if (galleryFiles.isNotEmpty)
                SizedBox(
                  height: 200,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemExtent: 112.5,
                    itemCount: galleryFiles.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: EdgeInsets.only(right: 5),
                        child: InkWell(
                          onTap: () {
                            _dialogBoxShow(index);
                          },
                          child: ClipRRect(
                            child: Image.file(galleryFiles[index]),
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
          Divider(),
          ElevatedButton(onPressed: _submitForm, child: Text("Submit")),
        ],
      ),
    );
  }

  void _showPicker({required BuildContext context}) {
    getImage(ImageSource.camera);
    //Navigator.of(context).pop();
  }

  void _dialogBoxShow(int index) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Delete Image"),
          content: Text("Are you sure you want to delete this image?"),
          actions: [
            TextButton(
              onPressed: () {
                _deletePhoto(index);
                Navigator.of(context).pop();
              },
              child: Text("Delete"),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text("Cancel"),
            ),
          ],
          icon: Icon(Icons.warning),
        );
      },
    );
  }

  void _deletePhoto(int index) {
    List<File> newList = [...galleryFiles];
    newList.removeAt(index);
    setState(() {
      galleryFiles = newList;
    });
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
}
