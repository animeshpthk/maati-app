import 'dart:convert';

import 'package:app_villagertracker/components/add_family_update_form/name_field.dart';
import 'package:app_villagertracker/components/add_meeting_form/note_field.dart';
import 'package:app_villagertracker/components/add_meeting_form/documents_field.dart';
import 'package:app_villagertracker/components/add_meeting_form/photos_field.dart';
import 'package:app_villagertracker/models/family.dart';
import 'package:app_villagertracker/models/family_update.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:app_villagertracker/services/logger.dart';

class AddFamilyUpdateForm extends StatefulWidget {
  final String userId;
  final Family family;
  final String optionStage;
  const AddFamilyUpdateForm({
    required this.userId,
    required this.family,
    required this.optionStage,
    super.key,
  });

  @override
  State<AddFamilyUpdateForm> createState() => _AddFamilyUpdateFormState();
}

class _AddFamilyUpdateFormState extends State<AddFamilyUpdateForm> {
  // A key for managing the form
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // // Variable to store the entered email
  String _name = '';
  // String _selectedValue = "Option_1_1";
  String? _notes;
  List<String> _docsFiles = [];
  List<String> _photosFiles = [];
  final List<String> _optionsList = [];

  @override
  void initState() {
    super.initState();
    // getOptions();
  }

  AppLogger logger = AppLogger();

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      FamilyUpdatePayload family = FamilyUpdatePayload(
        userId: widget.userId,
        currentStage: widget.optionStage,
        name: _name,
        notes: _notes,
        docs: _docsFiles + _photosFiles,
      );
      logger.i(jsonEncode(family.toJson()));
      await SingletonApiClient.apiClient
          .insertFamilyUpdate(widget.family.familyId, family)
          .then(
            (response) => {
              if (mounted)
                {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        "${response.message}, FamilyUpdate ID: ${response.result?.updateId}",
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
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            TextFormField(
              maxLength: 50,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                hintText: "Enter Headline",
              ),
              validator: (value) {
                if (value == null || value.isEmpty) return "Required";
                return null;
              },
              onSaved: (name) => setState(() {
                _name = name!;
              }),
            ),
            TextFormField(
              decoration: InputDecoration(border: OutlineInputBorder()),
              initialValue: widget.optionStage,
              readOnly: true,
            ),
            Divider(),
            PhotosField(
              allowGallery: false,
              onChanged: (pickeddocs) => {
                setState(() {
                  _photosFiles = pickeddocs;
                }),
              },
            ),
            DocumentsField(
              onChanged: (pickeddocs) => {
                setState(() {
                  _docsFiles = pickeddocs;
                }),
              },
            ),
            Divider(),
            NoteField(
              maxLength: 500,
              onSaved: (savedNote) => setState(() {
                _notes = savedNote;
              }),
            ),
            SizedBox(height: 10),
            ElevatedButton(onPressed: _submitForm, child: Text("Submit")),
          ],
        ),
      ),
    );
  }
}
