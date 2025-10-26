import 'dart:convert';

import 'package:app_villagertracker/components/add_family_update_form/note_field.dart';
import 'package:app_villagertracker/components/add_meeting_form/documents_field.dart';
import 'package:app_villagertracker/components/add_plot_form/name_field.dart';
import 'package:app_villagertracker/models/building.dart';
import 'package:app_villagertracker/models/plot_verification.dart';
import 'package:app_villagertracker/models/user.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:app_villagertracker/services/secure_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:app_villagertracker/services/logger.dart';

class AddPlotVerificationForm extends StatefulWidget {
  final String plotId;
  final String typeId;
  final String userId;
  final String villageId;
  final String? homeId; // ✅ optional for house verification

  const AddPlotVerificationForm({
    required this.plotId,
    required this.userId,
    required this.typeId,
    required this.villageId,
    this.homeId,
    super.key,
  });

  @override
  State<AddPlotVerificationForm> createState() =>
      _AddPlotVerificationFormState();
}

class _AddPlotVerificationFormState extends State<AddPlotVerificationForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  String _name = '';
  String? _selectedValue;
  String _notes = '';
  List<String> _docsFiles = [];
  List<Map<String, String>> buildingTypeIdList = [];

  AppLogger logger = AppLogger();

  void _getTypeIds() async {
    User? user = await AuthStorage.instance.getUser();
    await SingletonApiClient.apiClient
        .getBuildingsByVillageId(widget.villageId, user!.userId)
        .then((response) {
          setState(() {
            buildingTypeIdList = response.result!.items
                .firstWhere((item) => item.typeId == widget.typeId)
                .stages
                .map((stage) => {stage.stageId: stage.name})
                .toList();
          });
        })
        .catchError((error) {
          logger.e(error: error, "Error Occured");
          if (mounted) {
            final msg = error is DioException
                ? error.error.toString()
                : "Unexpected Error: $error";
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(msg)));
          }
        });
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final payload = PlotVerificationPayload(
        userId: widget.userId,
        currentStage: _selectedValue!,
        name: _name,
        docs: _docsFiles,
        notes: _notes,
        type: widget.homeId == null ? "plot" : "house", // ✅ dynamic type
      );

      logger.i(jsonEncode(payload.toJson()));

      try {
        final response = await SingletonApiClient.apiClient
            .insertPlotVerificaiton(
              widget.plotId,
              payload,
              widget.homeId, // ✅ pass homeId if exists
            );

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "${response.message}, Stage: ${response.result?.currentStage ?? 'N/A'}",
            ),
          ),
        );

        Navigator.pop(context);
      } catch (error) {
        final msg = error is DioException
            ? error.error.toString()
            : "Unexpected Error: $error";
        logger.e("Submission error", error: error);
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(msg)));
        }
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _getTypeIds();
  }

  @override
  Widget build(BuildContext context) {
    final label = widget.homeId == null
        ? "Choose Plot Building Stage"
        : "Choose Home Building Stage"; // ✅ dynamic label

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
            const Divider(),
            DropdownButtonFormField<String>(
              initialValue: _selectedValue,
              decoration: InputDecoration(
                labelText: label,
                border: const OutlineInputBorder(),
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
            const Divider(),
            DocumentsField(
              onChanged: (pickeddocs) => setState(() {
                _docsFiles = pickeddocs;
              }),
            ),
            const Divider(),
            NoteField(
              required: true,
              onSaved: (savedNote) => setState(() {
                _notes = savedNote!;
              }),
            ),
            ElevatedButton(onPressed: _submitForm, child: const Text("Submit")),
          ],
        ),
      ),
    );
  }
}
