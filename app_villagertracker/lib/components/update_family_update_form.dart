import 'dart:convert';

import 'package:app_villagertracker/components/add_family_update_form/documents_field.dart';
import 'package:app_villagertracker/components/add_family_update_form/name_field.dart';
import 'package:app_villagertracker/components/add_family_update_form/note_field.dart';
import 'package:app_villagertracker/models/family.dart';
import 'package:app_villagertracker/models/family_update.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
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
  List<PlatformFile> _docsFiles = [];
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
      _formKey.currentState!.save();
      final List<String> docs = _docsFiles.isEmpty
          ? []
          : _docsFiles.map((file) {
              final trimmedPath = file.path!.substring(
                file.path!.lastIndexOf('/') + 1,
              );
              return "https://cdn.example/$trimmedPath";
            }).toList();
      logger.i(docs);
      UpdateUpdate family = UpdateUpdate(
        userId: widget.userId,
        name: _name == widget.update.name ? null : _name,
        notes: _notes == widget.update.notes ? null : _notes,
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
                NameField(
                  initialValue: widget.update.name,
                  onSaved: (name) => setState(() {
                    _name = name;
                  }),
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
