import 'package:app_villagertracker/components/chipmenu.dart';
import 'package:app_villagertracker/components/custom_list_tile_for_families.dart';
import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:app_villagertracker/models/family.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:app_villagertracker/services/logger.dart';

class FamilyScreen extends StatefulWidget {
  final String villageId;
  final String userId;
  const FamilyScreen({
    required this.villageId,
    required this.userId,
    super.key,
  });

  @override
  State<FamilyScreen> createState() => _FamilyScreenState();
}

class _FamilyScreenState extends State<FamilyScreen> {
  late List<FamilySmall> responseFamilys = [];
  List<FamilySmall> familysFiltered = [];
  String _searchText = "";
  bool isLoading = true;
  bool errorPresent = false;
  AppLogger logger = AppLogger();
  List<String> _optionsList = ["Filter by option"];
  String _selectedValue = "Filter by option";
  Future getOptions() async {
    await SingletonApiClient.apiClient.getOptions().then(
      (options) => setState(() {
        _optionsList =
            ["Filter by option"] +
            (options.result?.items.map((option) => option.optionId).toList() ??
                ["Option_1"]);
        _selectedValue = _optionsList[0];
      }),
    );
  }

  Future<void> getResponse() async {
    setState(() {
      isLoading = true;
      errorPresent = false;
    });

    try {
      final response = await SingletonApiClient.apiClient
          .getBeneficiariesByVillageId(
            widget.villageId,
            _selectedValue == "Filter by option" ? null : _selectedValue,
          );
      logger.i(response.result.runtimeType);
      final items = response.result ?? [];
      responseFamilys = items.whereType<FamilySmall>().toList();
      familysFiltered = getList();

      responseFamilys.forEach((p) => logger.i(p.familyId));

      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(response.message)));
      }
    } catch (error) {
      setState(() {
        errorPresent = true;
      });

      if (error is DioException) {
        logger.e(error.error.toString(), error: error);
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(error.error.toString())));
        }
      } else {
        logger.e(error: error, "Unknown Error");
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("An Unexpected Exception Occurred")),
          );
        }
      }
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  List<FamilySmall> getList() {
    logger.i("hello");
    return responseFamilys
        .where(
          (family) =>
              family.mukhiyaName.toLowerCase().contains(_searchText) ||
              family.familyId.toLowerCase().contains(_searchText),
        )
        .toList()
        .where((family) {
          if (_selectedValue == 'Filter by option') return true;
          return family.relocationOption == _selectedValue;
        })
        .toList();
  }

  @override
  void initState() {
    super.initState();
    getOptions();
    getResponse();
  }

  @override
  Widget build(BuildContext context) {
    AppLocalizations? loc = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(loc?.families ?? "Families")),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(vertical: 20, horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              spacing: 10,
              children: [
                Expanded(
                  flex: 5,
                  child: SearchBar(
                    hintText: "Search Families",
                    leading: Icon(Icons.search),
                    padding: const WidgetStatePropertyAll<EdgeInsets>(
                      EdgeInsets.symmetric(horizontal: 16.0),
                    ),
                    onChanged: (text) {
                      setState(() {
                        _searchText = text.toLowerCase().trim();
                        familysFiltered = getList();
                      });
                    },
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Column(
                    children: [
                      ChipMenu(
                        selected: _selectedValue != "Filter by option",
                        menuItemList: _optionsList
                            .map((options) => (options, null))
                            .toList(),
                        initialSelectionIndex: 0,
                        onSelected: (value) {
                          setState(() {
                            _selectedValue = value;
                            familysFiltered = getList();
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (isLoading)
            Expanded(child: Center(child: CircularProgressIndicator())),
          if (errorPresent)
            Expanded(
              child: Center(
                child: Icon(
                  Icons.warning,
                  size: 200,
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.15),
                ),
              ),
            ),

          if (!isLoading && !errorPresent && familysFiltered.isNotEmpty)
            Expanded(
              child: ListView.separated(
                itemCount: familysFiltered.length,
                itemBuilder: (BuildContext context, int index) {
                  return CustomListTileForFamilies(
                    userId: widget.userId,
                    villageId: widget.villageId,
                    family: familysFiltered[index],
                  );
                },
                separatorBuilder: (BuildContext context, int index) {
                  return SizedBox(height: 10);
                },
              ),
            ),
          if (familysFiltered.isEmpty && !isLoading && !errorPresent)
            Expanded(child: Center(child: Text("No families found."))),
        ],
      ),
    );
  }
}
