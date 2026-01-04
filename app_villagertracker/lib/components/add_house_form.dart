import 'package:app_villagertracker/components/add_meeting_form/documents_field.dart';
import 'package:app_villagertracker/components/fam_search_bar_formfield.dart';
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
  final List<GlobalKey<FormState>> _subformKeys = [
    GlobalKey<FormState>(),
    GlobalKey<FormState>(),
    GlobalKey<FormState>(),
  ];

  bool _isLoading = true;

  Future<void> _initializeData() async {
    await Future.wait([_getTypeIds(), _loadFamilies()]);

    if (widget.initialData != null) {
      final fam = familys.firstWhere(
        (f) => f.familyId == widget.initialData!.familyId,
        orElse: () => familys.first,
      );

      // Initialize home details from initialData
      List<HomeDetail> initialHomeDetails = widget.initialData!.homeDetails;

      setState(() {
        selectedFam = fam;
        _numberOfHomes = widget.initialData!.numberOfHome;
        _homeDetails = List.from(initialHomeDetails); // Make a copy
        _typeId = widget.initialData!.typeId;
        _isLoading = false;
      });
    } else {
      setState(() {
        _isLoading = false;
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
            null,
          );
      setState(() {
        familys = response.result!;
      });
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

    // Check for duplicate mukhiya names
    final Set<String> mukhiyaNames = {};
    final List<String> duplicates = [];

    for (int i = 0; i < _homeDetails.length; i++) {
      final detail = _homeDetails[i];
      if (mukhiyaNames.contains(detail.mukhiyaName)) {
        duplicates.add(detail.mukhiyaName);
      } else {
        mukhiyaNames.add(detail.mukhiyaName);
      }
    }

    if (duplicates.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Duplicate mukhiya names found: ${duplicates.join(", ")}. '
            'Each home must have a unique mukhiya.',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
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
      homeDetails: _homeDetails,
    );

    logger.i("Collected Payload: ${payload.toJson().toString()}");
    if (widget.initialData == null) {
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
    } else {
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
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || familys.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;
    final padding = isSmallScreen ? 16.0 : 24.0;
    final horizontalPadding = isSmallScreen ? 16.0 : 32.0;

    final bool isEditMode = widget.initialData != null;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              SizedBox(height: padding),

              // 🧍 Main Mukhiya - REQUIRED
              if (familys.isNotEmpty)
                _responsiveRowBuilder(
                  context,
                  "Mukhiya name:",
                  isEditMode
                      ? TextFormField(
                          initialValue:
                              selectedFam?.mukhiyaName ??
                              widget.initialData?.mukhiyaName,
                          readOnly: true,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: isSmallScreen ? 14 : 16,
                          ),
                          decoration: InputDecoration(
                            border: const OutlineInputBorder(),
                            isDense: isSmallScreen,
                            contentPadding: isSmallScreen
                                ? const EdgeInsets.symmetric(
                                    vertical: 12,
                                    horizontal: 12,
                                  )
                                : const EdgeInsets.all(16),
                            hintText: "Mukhiya name",
                          ),
                        )
                      : FamilySearchDropdownField(
                          initialValue: widget.initialData?.mukhiyaName,
                          villageId: widget.villageId,
                          onSelected: (value) => {
                            setState(() {
                              selectedFam = value;
                            }),
                          },
                        ),
                ),

              SizedBox(height: padding),

              // Building Type - REQUIRED
              _responsiveRowBuilder(
                context,
                "Building Type:",
                isEditMode
                    ? TextFormField(
                        initialValue:
                            buildingTypeIdList
                                .firstWhereOrNull(
                                  (opt) => opt.keys.first == _typeId,
                                )
                                ?.values
                                .first ??
                            _typeId,
                        readOnly: true,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: isSmallScreen ? 14 : 16,
                        ),
                        decoration: InputDecoration(
                          border: const OutlineInputBorder(),
                          isDense: isSmallScreen,
                          contentPadding: isSmallScreen
                              ? const EdgeInsets.symmetric(
                                  vertical: 12,
                                  horizontal: 12,
                                )
                              : const EdgeInsets.all(16),
                          hintText: "Building type",
                        ),
                      )
                    : DropdownButtonFormField<String>(
                        initialValue: _typeId,
                        decoration: InputDecoration(
                          border: const OutlineInputBorder(),
                          isDense: isSmallScreen,
                          contentPadding: isSmallScreen
                              ? const EdgeInsets.symmetric(
                                  vertical: 12,
                                  horizontal: 8,
                                )
                              : const EdgeInsets.all(16),
                          hintText: "Select building type",
                        ),
                        items: buildingTypeIdList
                            .map(
                              (opt) => DropdownMenuItem(
                                value: opt.keys.first,
                                child: Text(
                                  "${opt.values.first} (${opt.keys.first})",
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: isSmallScreen ? 14 : 16,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (value) => setState(() {
                          _typeId = value;
                        }),
                        validator: (value) => value == null
                            ? "Please select building type"
                            : null,
                        hint: Text(
                          "Select building type",
                          style: TextStyle(fontSize: isSmallScreen ? 14 : 16),
                        ),
                      ),
              ),

              SizedBox(height: padding),

              // No of Houses - REQUIRED
              _responsiveRowBuilder(
                context,
                "No of Houses:",
                isEditMode
                    ? TextFormField(
                        initialValue: _numberOfHomes.toString(),
                        readOnly: true,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: isSmallScreen ? 14 : 16,
                        ),
                        decoration: InputDecoration(
                          border: const OutlineInputBorder(),
                          isDense: isSmallScreen,
                          contentPadding: isSmallScreen
                              ? const EdgeInsets.symmetric(
                                  vertical: 12,
                                  horizontal: 12,
                                )
                              : const EdgeInsets.all(16),
                          hintText: "Number of houses",
                        ),
                      )
                    : DropdownButtonFormField<int>(
                        initialValue: _numberOfHomes,
                        decoration: InputDecoration(
                          border: const OutlineInputBorder(),
                          isDense: isSmallScreen,
                          contentPadding: isSmallScreen
                              ? const EdgeInsets.symmetric(
                                  vertical: 12,
                                  horizontal: 8,
                                )
                              : const EdgeInsets.all(16),
                          hintText: "Select number of houses",
                        ),
                        items: [1, 2, 3]
                            .map(
                              (n) => DropdownMenuItem(
                                value: n,
                                child: Text(
                                  n.toString(),
                                  style: TextStyle(
                                    fontSize: isSmallScreen ? 14 : 16,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (val) => setState(() {
                          _numberOfHomes = val ?? 1;
                        }),
                        validator: (value) => value == null
                            ? "Please select number of houses"
                            : null,
                        hint: Text(
                          "Select number of houses",
                          style: TextStyle(fontSize: isSmallScreen ? 14 : 16),
                        ),
                      ),
              ),

              SizedBox(height: 30),

              // Only show home forms if main mukhiya is selected
              if (selectedFam != null && _typeId != null && _numberOfHomes > 0)
                ListView.builder(
                  itemCount: _numberOfHomes,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: EdgeInsets.only(bottom: padding),
                      child: _HomeDetailSubform(
                        formKey: _subformKeys[index],
                        villageId: widget.villageId,
                        index: index,
                        families: familys,
                        preselectedFamily: index == 0 ? selectedFam : null,
                        initialData:
                            widget.initialData != null &&
                                widget.initialData!.homeDetails.length > index
                            ? widget.initialData!.homeDetails[index]
                            : null,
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
                )
              else if (selectedFam == null || _typeId == null)
                Padding(
                  padding: EdgeInsets.only(top: padding),
                  child: Card(
                    elevation: 2,
                    child: Padding(
                      padding: EdgeInsets.all(padding),
                      child: Column(
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 48,
                            color: Colors.blue,
                          ),
                          SizedBox(height: 8),
                          Text(
                            "Please select Mukhiya Name and Building Type to continue",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: isSmallScreen ? 14 : 16,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              SizedBox(height: padding),

              // Responsive button - only enabled if all required fields are filled
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: (selectedFam != null && _typeId != null)
                      ? _submitForm
                      : null,
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(
                      vertical: isSmallScreen ? 16 : 20,
                    ),
                  ),
                  child: Text(
                    isEditMode ? "Update" : "Submit",
                    style: TextStyle(
                      fontSize: isSmallScreen ? 16 : 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              SizedBox(height: padding),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _responsiveRowBuilder(BuildContext context, String desc, Widget formW) {
  final screenWidth = MediaQuery.of(context).size.width;
  final isSmallScreen = screenWidth < 600;

  if (isSmallScreen) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(desc, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        SizedBox(height: 8),
        formW,
      ],
    );
  } else {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text(
              desc,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
        ),
        SizedBox(width: 16),
        Expanded(flex: 3, child: formW),
      ],
    );
  }
}

class _HomeDetailSubform extends StatefulWidget {
  final int index;
  final List<FamilySmall> families;
  final FamilySmall? preselectedFamily;
  final HomeDetail? initialData;
  final ValueChanged<HomeDetail> onSaved;
  final GlobalKey<FormState> formKey;
  final String villageId;

  const _HomeDetailSubform({
    required this.index,
    required this.families,
    required this.onSaved,
    required this.formKey,
    required this.villageId,
    this.preselectedFamily,
    this.initialData,
  });

  @override
  State<_HomeDetailSubform> createState() => _HomeDetailSubformState();
}

class _HomeDetailSubformState extends State<_HomeDetailSubform> {
  late TextEditingController _stageController;
  FamilySmall? _selectedFamily;
  List<String> _urls = [];

  @override
  void initState() {
    super.initState();
    _selectedFamily = widget.preselectedFamily;
    _stageController = TextEditingController();

    // Initialize from initialData if available
    if (widget.initialData != null) {
      _urls = List.from(widget.initialData!.docs);

      // If no preselected family but we have initial data, find the family
      if (_selectedFamily == null && widget.initialData!.familyId.isNotEmpty) {
        _selectedFamily = widget.families.firstWhereOrNull(
          (f) => f.familyId == widget.initialData!.familyId,
        );
      }
    }
  }

  @override
  void didUpdateWidget(covariant _HomeDetailSubform oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Update the selectedFamily when preselectedFamily changes (for first house)
    if (widget.index == 0 && widget.preselectedFamily != _selectedFamily) {
      setState(() {
        _selectedFamily = widget.preselectedFamily;
      });
    }
  }

  @override
  void dispose() {
    _stageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;
    final padding = isSmallScreen ? 12.0 : 16.0;

    final bool isEditMode = widget.initialData != null;

    return Form(
      key: widget.formKey,
      child: Card(
        elevation: 2,
        margin: EdgeInsets.zero,
        child: Padding(
          padding: EdgeInsets.all(padding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "🏠 House ${widget.index + 1}",
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontSize: isSmallScreen ? 16 : 18,
                ),
              ),

              SizedBox(height: padding),

              // First house (index 0) uses the main form's mukhiya name without search
              if (widget.index == 0)
                _responsiveRowBuilder(
                  context,
                  "Mukhiya Name:",
                  TextFormField(
                    // Get value from _selectedFamily which updates when preselectedFamily changes
                    initialValue:
                        widget.initialData?.mukhiyaName ??
                        _selectedFamily?.mukhiyaName,
                    readOnly: true,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: isSmallScreen ? 14 : 16,
                    ),
                    decoration: InputDecoration(
                      border: const OutlineInputBorder(),
                      isDense: isSmallScreen,
                      contentPadding: isSmallScreen
                          ? const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 12,
                            )
                          : const EdgeInsets.all(16),
                      hintText: "Will be filled from main mukhiya",
                    ),
                    onSaved: (val) {
                      final fam = _selectedFamily;
                      if (fam != null) {
                        widget.onSaved(
                          HomeDetail(
                            familyId: fam.familyId,
                            mukhiyaName: fam.mukhiyaName,
                            docs: _urls,
                          ),
                        );
                      }
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Mukhiya name is required";
                      }
                      return null;
                    },
                  ),
                )
              else
                // Other houses use search dropdown - REQUIRED
                _responsiveRowBuilder(
                  context,
                  "Mukhiya Name:",
                  isEditMode
                      ? TextFormField(
                          initialValue:
                              widget.initialData?.mukhiyaName ??
                              _selectedFamily?.mukhiyaName,
                          readOnly: true,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: isSmallScreen ? 14 : 16,
                          ),
                          decoration: InputDecoration(
                            border: const OutlineInputBorder(),
                            isDense: isSmallScreen,
                            contentPadding: isSmallScreen
                                ? const EdgeInsets.symmetric(
                                    vertical: 12,
                                    horizontal: 12,
                                  )
                                : const EdgeInsets.all(16),
                            hintText: "Mukhiya name",
                          ),
                          onSaved: (val) {
                            final fam = _selectedFamily;
                            if (fam != null) {
                              widget.onSaved(
                                HomeDetail(
                                  familyId: fam.familyId,
                                  mukhiyaName: fam.mukhiyaName,
                                  docs: _urls,
                                ),
                              );
                            }
                          },
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Mukhiya name is required";
                            }
                            return null;
                          },
                        )
                      : FormField<FamilySmall>(
                          builder: (FormFieldState<FamilySmall> field) {
                            return FamilySearchDropdownField(
                              villageId: widget.villageId,
                              initialValue: widget.initialData?.mukhiyaName,
                              onSelected: (value) {
                                field.didChange(value);
                                setState(() {
                                  _selectedFamily = value;
                                });
                              },
                            );
                          },
                          validator: (value) {
                            if (value == null) {
                              return "Please select a mukhiya name";
                            }
                            return null;
                          },
                          onSaved: (family) {
                            if (family != null) {
                              widget.onSaved(
                                HomeDetail(
                                  familyId: family.familyId,
                                  mukhiyaName: family.mukhiyaName,
                                  docs: _urls,
                                ),
                              );
                            }
                          },
                        ),
                ),

              SizedBox(height: padding),

              // Documents field - optional (left alone as requested)
              _responsiveRowBuilder(
                context,
                "Documents:",
                DocumentsField(
                  initialValue: _urls,
                  onChanged: (newUrls) {
                    setState(() {
                      _urls = newUrls;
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
