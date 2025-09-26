import 'dart:convert';

import 'package:app_villagertracker/components/add_family_update_form/documents_field.dart';
import 'package:app_villagertracker/components/add_family_update_form/name_field.dart';
import 'package:app_villagertracker/components/add_family_update_form/note_field.dart';
import 'package:app_villagertracker/models/family.dart';
import 'package:app_villagertracker/models/member_update.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:app_villagertracker/services/logger.dart';

class AddFamilyMemberUpdateForm extends StatefulWidget {
  final String userId;
  final FamilySmall family;
  const AddFamilyMemberUpdateForm({
    required this.userId,
    required this.family,
    super.key,
  });

  @override
  State<AddFamilyMemberUpdateForm> createState() =>
      _AddFamilyMemberUpdateFormState();
}

class _AddFamilyMemberUpdateFormState extends State<AddFamilyMemberUpdateForm> {
  // A key for managing the form
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // // Variable to store the entered email
  String _name = '';
  String _selectedValue = "Option_1_1";
  String _selectedMember = "Ramesh Kumar";
  String? _notes;
  List<PlatformFile> _docsFiles = [];
  List<String> _optionsList = [];
  List<String> _membersNameList = [];
  List<Member> _membersList = [];

  @override
  void initState() {
    super.initState();
    getOptions();
    getMembers();
  }

  Future getOptions() async {
    await SingletonApiClient.apiClient.getOptions().then(
      (options) => setState(() {
        _optionsList =
            options.result?.items
                .firstWhere(
                  (item) => item.optionId == widget.family.relocationOption,
                )
                .stages
                .where((stage) => !stage.deleted)
                .map((stage) => stage.stageId)
                .toList() ??
            ["Option_1_1", "Option_1_4", "Option_1_2", "Option_1_3"];
        _selectedValue = _optionsList[0];
      }),
    );
  }

  Future getMembers() async {
    await SingletonApiClient.apiClient
        .getFamily(widget.family.familyId)
        .then(
          (family) => setState(() {
            _membersList = family.result?.members.toList() ?? [];
            _membersNameList = _membersList
                .map((member) => member.name.toString())
                .toList();
            _selectedMember = _membersNameList[0];
          }),
        );
  }

  AppLogger logger = AppLogger();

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
      MemberUpdatePayload memberUpdate = MemberUpdatePayload(
        userId: widget.userId,
        name: _name,
        age: _membersList[_membersNameList.indexOf(_selectedMember)].age,
        gender: _membersList[_membersNameList.indexOf(_selectedMember)].gender
            .toString(),
        currentStage: _selectedValue,
        nameUpdate: _selectedMember,
        notes: _notes,
      );
      logger.i(jsonEncode(memberUpdate.toJson()));
      await SingletonApiClient.apiClient
          .insertMemberUpdate(widget.family.familyId, memberUpdate)
          .then(
            (response) => {
              if (mounted)
                {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        "${response.message}, MemberUpdate ID: ${response.result?.updateId}",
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
            NameField(
              onSaved: (name) => setState(() {
                _name = name;
              }),
            ),
            DropdownButtonFormField<String>(
              initialValue: _selectedMember,
              decoration: InputDecoration(
                labelText: "Choose Member Name",
                border: OutlineInputBorder(),
              ),
              items: _membersNameList
                  .asMap()
                  .entries
                  .map(
                    (option) => DropdownMenuItem(
                      value: option.value,
                      child: Text("Member ${option.key + 1}: ${option.value}"),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _selectedMember = value ?? "Ramesh Kumar";
                });
              },
              validator: (value) =>
                  value == null ? "Please select an option" : null,
            ),
            DropdownButtonFormField<String>(
              initialValue: _selectedValue,
              decoration: InputDecoration(
                labelText: "Choose Option Current Stage",
                border: OutlineInputBorder(),
              ),
              items: _optionsList
                  .asMap()
                  .entries
                  .map(
                    (option) => DropdownMenuItem(
                      value: option.value,
                      child: Text("Stage ${option.key + 1}: ${option.value}"),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _selectedValue = value ?? "Option_1_1";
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
              onSaved: (savedNote) => setState(() {
                _notes = savedNote;
              }),
            ),
            SizedBox(height: 40),
            ElevatedButton(onPressed: _submitForm, child: Text("Submit")),
          ],
        ),
      ),
    );
  }
}
