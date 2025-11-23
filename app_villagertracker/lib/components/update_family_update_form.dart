import 'dart:convert';

import 'package:app_villagertracker/components/add_family_update_form/name_field.dart';
import 'package:app_villagertracker/components/add_family_update_form/note_field.dart';
import 'package:app_villagertracker/components/add_meeting_form/documents_field.dart';
import 'package:app_villagertracker/components/add_meeting_form/photos_field.dart';
import 'package:app_villagertracker/models/family.dart';
import 'package:app_villagertracker/models/family_update.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:app_villagertracker/services/logger.dart';

class UpdateFamilyUpdateForm extends StatefulWidget {
  final String userId;
  final FamilyUpdate update;
  final String familyId;
  const UpdateFamilyUpdateForm({
    required this.userId,
    required this.update,
    required this.familyId,
    super.key,
  });

  @override
  State<UpdateFamilyUpdateForm> createState() => _UpdateFamilyUpdateFormState();
}

class _UpdateFamilyUpdateFormState extends State<UpdateFamilyUpdateForm> {
  // A key for managing the form
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // // Variable to store the entered email
  String _name = '';
  String? _notes;
  List<String> _docsFiles = [];
  List<String> _docsPhotos = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
  }

  AppLogger logger = AppLogger();

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        isLoading = true;
      });
      List<String> docs = _docsFiles + _docsPhotos;
      _formKey.currentState!.save();
      UpdateUpdate family = UpdateUpdate(
        userId: widget.userId,
        name: _name == widget.update.name ? null : _name,
        notes: _notes == widget.update.notes ? null : _notes,
        // TODO: PLEASE IMPLEMENT DOCS PROPERLY
        docs: docs.isNotEmpty
            ? docs == widget.update.docs
                  ? null
                  : docs
            : null,
      );
      logger.i(jsonEncode(family.toJson()));
      await SingletonApiClient.apiClient
          .updateFamilyUpdate(widget.familyId, widget.update.updateId, family)
          .then(
            (response) => {
              if (mounted)
                {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(response.message))),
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
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Stack(
        children: [
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                TextFormField(
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: "Enter Headline",
                  ),
                  initialValue: widget.update.name,
                  onSaved: (name) => setState(() {
                    _name = name!;
                  }),
                  validator: (name) {
                    if (name == null || name.isEmpty) return "Required";
                    return null;
                  },
                ),
                TextFormField(
                  decoration: InputDecoration(border: OutlineInputBorder()),
                  readOnly: true,
                  initialValue: widget.update.currentStage,
                ),
                PhotosField(
                  onChanged: (pickeddocs) => {
                    setState(() {
                      _docsPhotos = pickeddocs;
                    }),
                  },
                ),
                Divider(),
                DocumentsField(
                  onChanged: (pickeddocs) => {
                    setState(() {
                      _docsFiles = pickeddocs;
                    }),
                  },
                ),
                Divider(),
                NoteField(
                  initialValue: widget.update.notes,
                  onSaved: (savedNote) => setState(() {
                    _notes = savedNote;
                  }),
                ),
                SizedBox(height: 10),
                ElevatedButton(onPressed: _submitForm, child: Text("Submit")),
              ],
            ),
          ),
          if (isLoading)
            Positioned.fill(
              child: Center(
                child: Container(
                  color: Colors.black,
                  child: CircularProgressIndicator(),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
