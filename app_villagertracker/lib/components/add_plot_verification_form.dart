import 'dart:convert';
import 'package:app_villagertracker/components/add_meeting_form/note_field.dart';
import 'package:app_villagertracker/components/add_meeting_form/documents_field.dart';
import 'package:app_villagertracker/components/add_meeting_form/photos_field.dart';
import 'package:app_villagertracker/components/add_plot_form/name_field.dart';
import 'package:app_villagertracker/models/plot_verification.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:app_villagertracker/services/logger.dart';

class AddPlotVerificationForm extends StatefulWidget {
  final String plotId;
  final String typeId;
  final String userId;
  final String villageId;
  final String? homeId; // optional for house verification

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
  String _notes = '';
  List<String> _docsFiles = [];
  List<String> _docsPhotos = [];
  List<Map<String, String>> buildingTypeIdList = [];
  AppLogger logger = AppLogger();

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final payload = PlotVerificationPayload(
        userId: widget.userId,
        currentStage: widget.typeId,
        name: _name,
        docs: _docsFiles + _docsPhotos,
        notes: _notes,
        type: widget.homeId == null ? "plot" : "house",
      );

      logger.i(jsonEncode(payload.toJson()));

      try {
        final response = await SingletonApiClient.apiClient
            .insertPlotVerificaiton(widget.plotId, payload, widget.homeId);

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
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final scaleW = size.width / 400; // base width for scaling
    final scaleH = size.height / 800; // base height for scaling

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: 16 * scaleW,
        vertical: 12 * scaleH,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10 * scaleH,
          children: [
            TextFormField(
              initialValue: widget.typeId,
              decoration: InputDecoration(border: const OutlineInputBorder()),
              readOnly: true,
            ),
            TextFormField(
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                hintText: "Enter Headline",
              ),
              onSaved: (name) => setState(() {
                _name = name!;
              }),
              validator: (name) {
                if (name == null) return "Required";
                return null;
              },
            ),
            NoteField(
              required: true,
              maxLength: 500,
              onSaved: (savedNote) => setState(() {
                _notes = savedNote!;
              }),
            ),
            PhotosField(
              onChanged: (pickedPhotos) => setState(() {
                _docsPhotos = pickedPhotos;
              }),
            ),
            DocumentsField(
              onChanged: (pickeddocs) => setState(() {
                _docsFiles = pickeddocs;
              }),
            ),
            ElevatedButton(onPressed: _submitForm, child: const Text("Submit")),
          ],
        ),
      ),
    );
  }
}
