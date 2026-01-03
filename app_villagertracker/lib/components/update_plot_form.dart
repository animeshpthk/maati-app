import 'dart:io';
import 'package:app_villagertracker/components/add_meeting_form/documents_field.dart';
import 'package:app_villagertracker/components/add_plot_form/name_field.dart';
import 'package:app_villagertracker/models/user.dart';
import 'package:app_villagertracker/services/secure_storage.dart';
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
  late String name;
  late String typeId;
  late String villageId;
  List<String> urls = <String>[];
  List<Map<String, String>> buildingTypeIdList = [];

  @override
  void initState() {
    super.initState();
    // Initialize fields from existing plot
    name = widget.plot.name;
    typeId = widget.plot.typeId;
    villageId = widget.plot.villageId;
    urls = widget.plot.docs;
    _getTypeIds();
  }

  void _getTypeIds() async {
    User? user = await AuthStorage.instance.getUser();
    await SingletonApiClient.apiClient
        .getBuildingsByVillageId(widget.plot.villageId, user!.userId)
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

  PlotPayload buildUpdate() {
    return PlotPayload(
      name: name,
      typeId: typeId,
      villageId: villageId,
      docs: urls,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          NameField(
            initialValue: name,
            onSaved: (nameUpdated) => setState(() {
              name = nameUpdated;
            }),
          ),
          DropdownButtonFormField<String>(
            initialValue: typeId,
            decoration: InputDecoration(
              labelText: "Choose Building Type",
              border: OutlineInputBorder(),
            ),
            items: buildingTypeIdList
                .map(
                  (option) => DropdownMenuItem(
                    value: option.keys.first,
                    child: Text("${option.keys.first}: ${option.values.first}"),
                  ),
                )
                .toList(),
            onChanged: (value) {
              setState(() {
                typeId = value ?? "";
              });
            },
          ),

          // DropdownButtonFormField<String>(
          //   initialValue: familyId,
          //   decoration: InputDecoration(
          //     labelText: "Choose Family",
          //     border: OutlineInputBorder(),
          //   ),
          //   items: <String>[]
          //       .map(
          //         (option) => DropdownMenuItem(
          //           value: option,
          //           child: Text("Family ${option.split("_").last}: $option"),
          //         ),
          //       )
          //       .toList(),
          //   onChanged: (value) {
          //     setState(() {
          //       familyId = familyId == value ? null : value;
          //     });
          //   },
          //   validator: (value) => null,
          // ),
          DocumentsField(
            onChanged: (changedUrls) => setState(() {
              urls = changedUrls;
            }),
          ),
          SizedBox(height: 20),
          ElevatedButton(onPressed: _submitForm, child: const Text("Save")),
        ],
      ),
    );
  }
}
