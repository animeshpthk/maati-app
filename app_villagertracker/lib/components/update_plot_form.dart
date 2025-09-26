import 'dart:io';
import 'package:app_villagertracker/components/add_plot_form/name_field.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:app_villagertracker/models/building.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:app_villagertracker/services/logger.dart';

class EditPlotForm extends StatefulWidget {
  final Plot plot;

  const EditPlotForm({super.key, required this.plot});

  @override
  State<EditPlotForm> createState() => _EditPlotFormState();
}

class _EditPlotFormState extends State<EditPlotForm> {
  final _formKey = GlobalKey<FormState>();
  AppLogger logger = AppLogger();

  DateTime? time;
  List<File> galleryFiles = [];
  late String name;
  late String typeId;
  late String villageId;
  String? familyId;

  @override
  void initState() {
    super.initState();
    // Initialize fields from existing plot
    name = widget.plot.name;
    typeId = widget.plot.typeId;
    villageId = widget.plot.villageId;
    familyId = widget.plot.familyId;
  }

  PlotPayload buildUpdate() {
    return PlotPayload(
      name: name,
      typeId: typeId,
      villageId: villageId,
      familyId: familyId == widget.plot.familyId ? null : familyId,
      isEdit: true,
    );
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      final update = buildUpdate();
      logger.i(update.toJson().toString());

      await SingletonApiClient.apiClient
          .updatePlot(widget.plot.plotId, update)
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
                      'Failed to update plot: ${error.error.toString()}',
                    ),
                  ),
                );
              }
            } else {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed to update plot: $error')),
                );
              }
            }
          });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          NameField(
            initialValue: name,
            onSaved: (nameUpdated) => setState(() {
              name = nameUpdated;
            }),
          ),
          const Divider(),
          DropdownButtonFormField<String>(
            initialValue: typeId,
            decoration: InputDecoration(
              labelText: "Choose Building Type",
              border: OutlineInputBorder(),
            ),
            items: ["btype_V001_1", "btype_V001_2", "btype_V001_3"]
                .map(
                  (option) => DropdownMenuItem(
                    value: option,
                    child: Text("Option ${option.split("_").last}: $option"),
                  ),
                )
                .toList(),
            onChanged: (value) {
              setState(() {
                typeId = value ?? "btype_V001_1";
              });
            },
            validator: (value) =>
                value == null ? "Please select an option" : null,
          ),

          const Divider(),
          DropdownButtonFormField<String>(
            initialValue: familyId,
            decoration: InputDecoration(
              labelText: "Choose Family",
              border: OutlineInputBorder(),
            ),
            items: ["fam_V001_1", "fam_V001_2"]
                .map(
                  (option) => DropdownMenuItem(
                    value: option,
                    child: Text("Family ${option.split("_").last}: $option"),
                  ),
                )
                .toList(),
            onChanged: (value) {
              setState(() {
                familyId = familyId == value ? null : value;
              });
            },
            validator: (value) => null,
          ),
          // Venue

          // Notes

          // Time (can replace with date picker)
          ElevatedButton(onPressed: _submitForm, child: const Text("Save")),
        ],
      ),
    );
  }
}
