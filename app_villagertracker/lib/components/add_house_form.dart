import 'package:app_villagertracker/components/add_meeting_form/documents_field.dart';
import 'package:collection/collection.dart';
import 'package:app_villagertracker/services/secure_storage.dart';
import 'package:flutter/material.dart';
import 'package:app_villagertracker/models/family.dart';
import 'package:app_villagertracker/models/house.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:dio/dio.dart';

class AddHouseForm extends StatefulWidget {
  final String userId;
  final String villageId;
  final House? initialData;
  const AddHouseForm({
    required this.villageId,
    required this.userId,
    this.initialData,
    super.key,
  });

  @override
  State<AddHouseForm> createState() => _AddHouseFormState();
}

class _AddHouseFormState extends State<AddHouseForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final AppLogger logger = AppLogger();

  String? _typeId;
  int _numberOfHomes = 1;
  FamilySmall? selectedFam;

  List<Map<String, String>> buildingTypeIdList = [];
  List<FamilySmall> familys = [];
  List<HomeDetail> _homeDetails = [];
  List<GlobalKey<FormState>> _subformKeys = [
    GlobalKey<FormState>(),
    GlobalKey<FormState>(),
    GlobalKey<FormState>(),
  ];
  Future<void> _initializeData() async {
    await Future.wait([_getTypeIds(), _loadFamilies()]);

    if (widget.initialData != null) {
      final fam = familys.firstWhere(
        (f) => f.familyId == widget.initialData!.familyId,
        orElse: () => familys.first,
      );
      setState(() {
        selectedFam = fam;
        _numberOfHomes = widget.initialData!.numberOfHome;
        _homeDetails = widget.initialData!.homeDetails;
        _typeId = widget.initialData!.typeId;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _getTypeIds() async {
    try {
      final user = await AuthStorage.instance.getUser();
      final response = await SingletonApiClient.apiClient
          .getBuildingsByVillageId(widget.villageId, user!.userId);
      buildingTypeIdList = response.result!.items
          .map((b) => {b.typeId: b.name})
          .toList();
    } catch (error) {
      logger.e(error: error, "Error fetching type ids");
    }
  }

  Future<void> _loadFamilies() async {
    try {
      final response = await SingletonApiClient.apiClient
          .getBeneficiariesByVillageId(
            widget.villageId,
            null,
            null,
            null,
            null,
          );
      familys = response.result!;
    } catch (error) {
      logger.e(error: error, "Error fetching families");
    }
  }

  void _submitForm() {
    _homeDetails = [];
    if (!_formKey.currentState!.validate()) return;

    bool allValid = true;
    for (int i = 0; i < _numberOfHomes; i++) {
      final key = _subformKeys[i];
      if (!(key.currentState?.validate() ?? false)) {
        allValid = false;
      }
    }
    if (!allValid) return;

    // save everything
    _formKey.currentState!.save();
    for (int i = 0; i < _numberOfHomes; i++) {
      _subformKeys[i].currentState?.save();
    }
    HousePayload payload = HousePayload(
      mukhiyaName: selectedFam!.mukhiyaName,
      numberOfHome: _numberOfHomes,
      typeId: _typeId!,
      villageId: widget.villageId,
      familyId: selectedFam!.familyId,
      homeDetails: _homeDetails,
    );
    HouseUpdate updPayload = HouseUpdate(
      mukhiyaName: selectedFam!.mukhiyaName == widget.initialData?.mukhiyaName
          ? null
          : selectedFam!.mukhiyaName,
      villageId: widget.villageId,
      familyId: selectedFam!.familyId == widget.initialData?.familyId
          ? null
          : selectedFam!.familyId,
      homeDetails: _homeDetails == widget.initialData?.homeDetails
          ? null
          : _homeDetails,
    );

    logger.i("Collected Payload: ${payload.toJson().toString()}");
    if (widget.initialData == null)
      SingletonApiClient.apiClient
          .insertHouse(payload)
          .then((response) {
            logger.i(response.message);
            if (mounted) {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(response.message)));
            }
          })
          .catchError((error) {
            logger.e(error: error, error);
            if (error is DioException) {
              if (mounted)
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(error.error.toString())));
            } else {
              if (mounted)
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Unexpected Error: $error")),
                );
            }
          });
    else
      SingletonApiClient.apiClient
          .updateHouse(widget.initialData!.plotId, updPayload)
          .then((response) {
            logger.i(response.message);
            if (mounted) {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(response.message)));
            }
          })
          .catchError((error) {
            logger.e(error: error, error);
            if (error is DioException) {
              if (mounted)
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(error.error.toString())));
            } else {
              if (mounted)
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Unexpected Error: $error")),
                );
            }
          });
  }

  @override
  Widget build(BuildContext context) {
    if (familys.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          spacing: 10,
          children: [
            // 🧍 Main Mukhiya
            if (familys.isNotEmpty)
              _rowBuilder(
                "Mukhiya name:",
                DropdownButtonFormField<FamilySmall>(
                  initialValue: selectedFam,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                  items: familys
                      .map(
                        (family) => DropdownMenuItem(
                          value: family,
                          child: Text(family.mukhiyaName),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => setState(() {
                    selectedFam = value;
                  }),
                  validator: (value) =>
                      value == null ? "Please select a family" : null,
                ),
              ),

            _rowBuilder(
              "Building Type:",
              DropdownButtonFormField<String>(
                initialValue: _typeId,
                decoration: const InputDecoration(border: OutlineInputBorder()),
                items: buildingTypeIdList
                    .map(
                      (opt) => DropdownMenuItem(
                        value: opt.keys.first,
                        child: Text("${opt.values.first} (${opt.keys.first})"),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() {
                  _typeId = value;
                }),
                validator: (value) =>
                    value == null ? "Please select building type" : null,
              ),
            ),

            _rowBuilder(
              "No of Houses:",
              DropdownButtonFormField<int>(
                initialValue: _numberOfHomes,
                decoration: const InputDecoration(border: OutlineInputBorder()),
                items: [1, 2, 3]
                    .map(
                      (n) =>
                          DropdownMenuItem(value: n, child: Text(n.toString())),
                    )
                    .toList(),
                onChanged: (val) => setState(() {
                  _numberOfHomes = val ?? 1;
                }),
              ),
            ),

            const SizedBox(height: 30),

            ListView.builder(
              itemCount: _numberOfHomes,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: _HomeDetailSubform(
                    formKey: _subformKeys[index],
                    index: index,
                    families: familys,
                    preselectedFamily: index == 0 ? selectedFam : null,
                    onSaved: (detail) {
                      if (_homeDetails.length > index) {
                        _homeDetails[index] = detail;
                      } else {
                        _homeDetails.add(detail);
                      }
                    },
                  ),
                );
              },
            ),

            ElevatedButton(onPressed: _submitForm, child: const Text("Submit")),
          ],
        ),
      ),
    );
  }
}

Widget _rowBuilder(String desc, Widget formW) {
  return Row(
    children: [
      Expanded(child: Text(desc)),
      const SizedBox(width: 10),
      Expanded(flex: 3, child: formW),
    ],
  );
}

class _HomeDetailSubform extends StatefulWidget {
  final int index;
  final List<FamilySmall> families;
  final FamilySmall? preselectedFamily;
  final ValueChanged<HomeDetail> onSaved;
  final GlobalKey<FormState> formKey; // 👈 new

  const _HomeDetailSubform({
    required this.index,
    required this.families,
    required this.onSaved,
    required this.formKey, // 👈 required now
    this.preselectedFamily,
    super.key,
  });

  @override
  State<_HomeDetailSubform> createState() => _HomeDetailSubformState();
}

class _HomeDetailSubformState extends State<_HomeDetailSubform> {
  late TextEditingController _stageController;
  FamilySmall? _selectedFamily;

  @override
  void initState() {
    super.initState();
    _selectedFamily = widget.preselectedFamily;
    _stageController = TextEditingController();
  }

  @override
  void dispose() {
    _stageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    List<String> urls = [];
    return Form(
      key: widget.formKey, // 👈 this is now the correct form key
      child: Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Text(
                "🏠 House ${widget.index + 1}",
                style: Theme.of(context).textTheme.titleMedium,
              ),

              if (widget.preselectedFamily == null)
                _rowBuilder(
                  "Mukhiya Name:",
                  DropdownButtonFormField<FamilySmall>(
                    initialValue: _selectedFamily,
                    decoration: const InputDecoration(
                      labelText: "Mukhiya name",
                      border: OutlineInputBorder(),
                    ),
                    items: widget.families
                        .map(
                          (family) => DropdownMenuItem(
                            value: family,
                            child: Text(family.mukhiyaName),
                          ),
                        )
                        .toList(),
                    onChanged: (value) => setState(() {
                      _selectedFamily = value;
                    }),
                    validator: (value) =>
                        value == null ? "Please select a mukhiya" : null,
                    onSaved: (val) {
                      final fam = widget.preselectedFamily ?? _selectedFamily!;
                      widget.onSaved(
                        HomeDetail(
                          familyId: fam.familyId,
                          mukhiyaName: fam.mukhiyaName,
                          docs: urls,
                        ),
                      );
                    },
                  ),
                )
              else
                _rowBuilder(
                  "Mukhiya Name:",
                  TextFormField(
                    initialValue: widget.preselectedFamily!.mukhiyaName,
                    readOnly: true,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                    // decoration: const InputDecoration(
                    //   border: OutlineInputBorder(),
                    // ),
                    onSaved: (val) {
                      final fam = widget.preselectedFamily ?? _selectedFamily!;
                      widget.onSaved(
                        HomeDetail(
                          familyId: fam.familyId,
                          mukhiyaName: fam.mukhiyaName,
                          docs: urls,
                        ),
                      );
                    },
                  ),
                ),
              _rowBuilder(
                "Documents:",
                DocumentsField(
                  onChanged: (newUrls) {
                    setState(() {
                      urls = newUrls;
                    });
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
