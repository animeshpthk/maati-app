import 'dart:convert';

import 'package:app_villagertracker/components/add_meeting_form/documents_field.dart';
import 'package:app_villagertracker/components/add_plot_form/name_field.dart';
import 'package:app_villagertracker/models/feedback.dart';
import 'package:app_villagertracker/models/villages.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:validators/validators.dart';

class AddFeedbackForm extends StatefulWidget {
  const AddFeedbackForm({super.key});

  @override
  State<AddFeedbackForm> createState() => _AddFeedbackFormState();
}

class _AddFeedbackFormState extends State<AddFeedbackForm> {
  // A key for managing the form
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // // Variable to store the entered email
  String _name = '';
  Type selectedType = Type.family;
  FeedbackType selectedFeedbackType = FeedbackType.complaint;
  String? _villageId;
  String? _emailId;
  String? _familyId;
  String? _plotId;
  String? _comment;
  String? _mobile;
  List<String> _uploadedDocs = [];

  AppLogger logger = AppLogger();

  List<Village> villageIdList = [];

  void _getTypeIds() async {
    await SingletonApiClient.apiClient
        .getVillages()
        .then((response) {
          setState(() {
            villageIdList = response.result!;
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
      logger.i("saved");
      FeedbackPayload feedback = FeedbackPayload(
        feedbackType: selectedFeedbackType,
        type: selectedType,
        name: _name,
        mobile: _mobile!,
        email: _emailId == null
            ? null
            : _emailId!.isEmpty
            ? null
            : _emailId,
        villageId: _villageId!,
        comments: _comment!,
        docs: _uploadedDocs,
        familyId: selectedType == Type.family ? _familyId! : null,
        plotId: selectedType == Type.plot ? _plotId! : null,
      );
      logger.i(jsonEncode(feedback.toJson()));
      await SingletonApiClient.apiClient
          .submitFeedback(feedback)
          .then(
            (response) => {
              logger.i(response.toJson((stuff) => stuff.toString())),
              if (mounted)
                {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        "${response.message}, Feedback ID: ${response.result?.toString() ?? "null"}",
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
            _rowBuilder(
              "Feedback or Complaint:",
              DropdownMenuFormField<FeedbackType>(
                width: double.infinity,
                menuStyle: MenuStyle(
                  // 👇 Force the menu to match the trigger width
                  alignment: AlignmentDirectional.bottomStart,
                ),
                initialSelection: selectedFeedbackType,
                inputDecorationTheme: Theme.of(context).inputDecorationTheme,
                dropdownMenuEntries: FeedbackType.values
                    .map(
                      (ft) =>
                          DropdownMenuEntry(value: ft, label: ft.displayName),
                    )
                    .toList(),
                onSelected: (value) {
                  if (value != null) selectedFeedbackType = value;
                },
                validator: (value) => requiredValidator(value),
              ),
            ),
            _rowBuilder(
              "Feedback Type",
              DropdownMenuFormField<Type>(
                width: double.infinity,
                menuStyle: MenuStyle(
                  // 👇 Force the menu to match the trigger width
                  alignment: AlignmentDirectional.bottomStart,
                ),
                initialSelection: selectedType,
                inputDecorationTheme: Theme.of(context).inputDecorationTheme,
                dropdownMenuEntries: Type.values
                    .map(
                      (ft) =>
                          DropdownMenuEntry(value: ft, label: ft.displayName),
                    )
                    .toList(),
                onSelected: (value) {
                  if (value != null) {
                    setState(() {
                      selectedType = value;
                    });
                  }
                },
                validator: (value) => requiredValidator(value),
              ),
            ),
            _rowBuilder(
              "Village:",
              DropdownMenuFormField<String>(
                initialSelection: null,
                menuStyle: MenuStyle(
                  // 👇 Force the menu to match the trigger width
                  fixedSize: WidgetStatePropertyAll(
                    Size.fromHeight(180), // adjust padding
                  ),
                  alignment: AlignmentDirectional.bottomStart,
                ),
                width: double.infinity,
                inputDecorationTheme: Theme.of(context).inputDecorationTheme,
                dropdownMenuEntries: villageIdList
                    .map(
                      (village) => DropdownMenuEntry(
                        value: village.villageId,
                        label: village.name,
                      ),
                    )
                    .toList(),
                validator: (value) => requiredValidator(value),
                onSelected: (value) {
                  if (value != null) {
                    setState(() {
                      _villageId = value;
                    });
                  }
                },
              ),
            ),
            _rowBuilder(
              "Name:",
              NameField(
                onSaved: (name) => setState(() {
                  _name = name;
                }),
              ),
            ),
            _rowBuilder(
              "E-mail",
              TextFormField(
                decoration: InputDecoration(hintText: "Enter E-mail"),
                validator: (value) => emailValidator(value),
                onSaved: (email) => setState(() {
                  _emailId = email ?? "";
                }),
              ),
            ),
            _rowBuilder(
              "Mobile",
              TextFormField(
                decoration: InputDecoration(hintText: "Enter Mobile Number"),
                validator: (value) => mobileValidator(value),
                onSaved: (mobile) => setState(() {
                  _mobile = mobile ?? "";
                }),
              ),
            ),
            _rowBuilder(
              "Comment:",
              TextFormField(
                decoration: InputDecoration(hintText: "Enter Comment"),
                validator: (value) => requiredValidator(value),
                onSaved: (comment) => setState(() {
                  _comment = comment ?? "";
                }),
              ),
            ),
            if (selectedType == Type.plot) ...[
              _rowBuilder(
                "Plot ID:",
                TextFormField(
                  decoration: InputDecoration(hintText: "Enter Plot Id"),
                  validator: (value) => requiredValidator(value),
                  onSaved: (plotId) => setState(() {
                    _plotId = plotId ?? "";
                  }),
                ),
              ),
            ] else if (selectedType == Type.family) ...[
              _rowBuilder(
                "Family ID:",
                TextFormField(
                  decoration: InputDecoration(hintText: "Enter Family Id"),
                  validator: (value) => requiredValidator(value),
                  onSaved: (familyId) => setState(() {
                    _familyId = familyId ?? "";
                  }),
                ),
              ),
            ],
            SizedBox(height: 20),
            DocumentsField(
              onChanged: (newupdatedvalues) {
                setState(() {
                  _uploadedDocs = newupdatedvalues;
                });
              },
            ),
            SizedBox(height: 20),
            ElevatedButton(onPressed: _submitForm, child: Text("Submit")),
          ],
        ),
      ),
    );
  }
}

Widget _rowBuilder(String desc, Widget formW) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Expanded(child: Text(desc)),
      Expanded(flex: 3, child: formW),
    ],
  );
}

String? requiredValidator(dynamic value) {
  if (value == null || (value is String && value.isEmpty)) return "Required";
  return null;
}

String? emailValidator(String? value) {
  if (value == null || value.isEmpty) {
    return null;
  } else if (!isEmail(value)) {
    return "Invalid E-mail";
  }
  return null;
}

String? mobileValidator(String? value) {
  if (value == null || value.isEmpty) {
    return "Required";
  } else if (isInt(value) && isLength(value, 10, 10)) {
    return null;
  }
  return "Invalid Mobile Number";
}
