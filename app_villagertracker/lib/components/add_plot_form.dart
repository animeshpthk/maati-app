import 'dart:convert';

import 'package:app_villagertracker/components/add_meeting_form/documents_field.dart';
import 'package:app_villagertracker/components/add_plot_form/name_field.dart';
import 'package:app_villagertracker/models/building.dart';
import 'package:app_villagertracker/models/user.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:app_villagertracker/services/secure_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:app_villagertracker/services/logger.dart';

class AddPlotForm extends StatefulWidget {
  final String villageId;
  const AddPlotForm({required this.villageId, super.key});

  @override
  State<AddPlotForm> createState() => _AddPlotFormState();
}

class _AddPlotFormState extends State<AddPlotForm> {
  // A key for managing the form
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // // Variable to store the entered email
  String _name = '';
  String? _selectedValue;
  List<String> _selectedUrls = [];

  AppLogger logger = AppLogger();

  List<Map<String, String>> buildingTypeIdList = [];

  void _getTypeIds() async {
    User? user = await AuthStorage.instance.getUser();
    await SingletonApiClient.apiClient
        .getBuildingsByVillageId(widget.villageId, user!.userId)
        .then((response) {
          setState(() {
            buildingTypeIdList = response.result!.items
                .map((building) => {building.typeId: building.name})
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
      PlotPayload plot = PlotPayload(
        villageId: widget.villageId,
        typeId: _selectedValue!,
        name: _name,
        isEdit: false,
        docs: _selectedUrls,
      );
      logger.i(jsonEncode(plot.toJson()));
      await SingletonApiClient.apiClient
          .insertPlot(plot)
          .then(
            (response) => {
              if (mounted)
                {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        "${response.message}, Plot ID: ${response.result?.plotId}",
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
            DropdownButtonFormField<String>(
              initialValue: _selectedValue,
              decoration: InputDecoration(
                labelText: "Choose Building Type",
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
                  _selectedValue = value ?? "btype_V001_1";
                });
              },
              validator: (value) =>
                  value == null ? "Please select an option" : null,
            ),
            DocumentsField(
              onChanged: (selectedUrls) => setState(() {
                _selectedUrls = selectedUrls;
              }),
            ),
            ElevatedButton(onPressed: _submitForm, child: Text("Submit")),
          ],
        ),
      ),
    );
  }
}
