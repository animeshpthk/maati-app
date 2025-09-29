import 'dart:convert';

import 'package:app_villagertracker/components/add_family_update_form/documents_field.dart';
import 'package:app_villagertracker/components/add_family_update_form/note_field.dart';
import 'package:app_villagertracker/components/add_plot_form/name_field.dart';
import 'package:app_villagertracker/models/building.dart';
import 'package:app_villagertracker/models/plot_verification.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:app_villagertracker/services/logger.dart';

class AddPlotVerificationForm extends StatefulWidget {
  final Plot plot;
  final String userId;
  const AddPlotVerificationForm({
    required this.plot,
    required this.userId,
    super.key,
  });

  @override
  State<AddPlotVerificationForm> createState() =>
      _AddPlotVerificationFormState();
}

class _AddPlotVerificationFormState extends State<AddPlotVerificationForm> {
  // A key for managing the form
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // // Variable to store the entered email
  String _name = '';
  String? _selectedValue;

  AppLogger logger = AppLogger();

  List<Map<String, String>> buildingTypeIdList = [];
  String _notes = '';
  List<PlatformFile> _docsFiles = [];

  void _getTypeIds() async {
    await SingletonApiClient.apiClient
        .getBuildingsByVillageId(widget.plot.villageId)
        .then((response) {
          setState(() {
            buildingTypeIdList = response.result!.items
                .firstWhere((item) => item.typeId == widget.plot.typeId)
                .stages
                .map((stage) => {stage.stageId: stage.name})
                .toList();
          });
        })
        .catchError((error) {
          logger.e(error: error, "Error Occured");
          if (error is DioException) {
            if (mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(error.error.toString())));
            }
          } else {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Unexpected Error: $error")),
              );
            }
          }
        });
  }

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
        currentStage: _selectedValue!,
        name: _name,
        docs: docs,
        notes: _notes,
      );
      logger.i(jsonEncode(plotv.toJson()));
      await SingletonApiClient.apiClient
          .insertPlotVerificaiton(widget.plot.plotId, plotv)
          .then(
            (response) => {
              if (mounted)
                {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        "${response.message}, PlotVerification ID: ${response.result?.currentStage}",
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
    _getTypeIds();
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
            ),
            Divider(),
            DropdownButtonFormField<String>(
              initialValue: _selectedValue,
              decoration: InputDecoration(
                labelText: "Choose Plot Building Stage",
                border: OutlineInputBorder(),
              ),
              items: buildingTypeIdList
                  .map(
                    (option) => DropdownMenuItem(
                      value: option.keys.first,
                      child: Text(
                        "${option.keys.first}: ${option.values.first}",
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _selectedValue = value;
                });
              },
              validator: (value) =>
                  value == null ? "Please select an option" : null,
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
