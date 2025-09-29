import 'dart:convert';

import 'package:app_villagertracker/components/add_family_update_form/documents_field.dart';
import 'package:app_villagertracker/components/add_family_update_form/note_field.dart';
import 'package:app_villagertracker/components/add_plot_form/name_field.dart';
import 'package:app_villagertracker/models/plot_verification.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:app_villagertracker/services/logger.dart';

class UpdatePlotVerificationForm extends StatefulWidget {
  final PlotVerification plotv;
  final String plotId;
  final String userId;
  const UpdatePlotVerificationForm({
    required this.plotv,
    required this.plotId,
    required this.userId,
    super.key,
  });

  @override
  State<UpdatePlotVerificationForm> createState() =>
      _UpdatePlotVerificationFormState();
}

class _UpdatePlotVerificationFormState
    extends State<UpdatePlotVerificationForm> {
  // A key for managing the form
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // // Variable to store the entered email
  String _name = '';

  AppLogger logger = AppLogger();

  String _notes = '';
  List<PlatformFile> _docsFiles = [];

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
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
      PlotVerificationPayload plotv = PlotVerificationPayload(
        userId: widget.userId,
        name: _name == widget.plotv.name ? null : _name,
        docs: docs.isEmpty ? widget.plotv.docs : docs,
        notes: _notes == widget.plotv.notes ? null : _notes,
      );
      logger.i(jsonEncode(plotv.toJson()));
      await SingletonApiClient.apiClient
          .updatePlotVerification(
            widget.plotId,
            widget.plotv.verificationId,
            plotv,
          )
          .then(
            (response) => {
              if (mounted)
                {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        "${response.message}, Result: ${response.result}",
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
  void initState() {
    super.initState();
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
            NameField(
              onSaved: (name) => setState(() {
                _name = name;
              }),
              initialValue: widget.plotv.name,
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
              initialValue: widget.plotv.notes,
              required: true,
              onSaved: (savedNote) => setState(() {
                _notes = savedNote!;
              }),
            ),
            ElevatedButton(onPressed: _submitForm, child: Text("Submit")),
          ],
        ),
      ),
    );
  }
}
