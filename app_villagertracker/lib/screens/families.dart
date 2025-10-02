import 'package:app_villagertracker/components/custom_list_tile_for_families.dart';
import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:app_villagertracker/models/family.dart';
import 'package:app_villagertracker/screens/edit_family.dart';
import 'package:app_villagertracker/screens/edit_family_member.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:app_villagertracker/services/logger.dart';

class FamilyScreen extends StatefulWidget {
  final String villageId;
  const FamilyScreen({required this.villageId, super.key});

  @override
  State<FamilyScreen> createState() => _FamilyScreenState();
}

class _FamilyScreenState extends State<FamilyScreen> {
  late List<FamilySmall> responseFamilys = [];
  bool isLoading = true;
  bool errorPresent = false;
  AppLogger logger = AppLogger();
  List<String> _optionsList = ["All"];
  String _selectedValue = "All";
  Future getOptions() async {
    await SingletonApiClient.apiClient.getOptions().then(
      (options) => setState(() {
        _optionsList =
            ["All"] +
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
            _selectedValue == "All" ? null : _selectedValue,
          );
      logger.i(response.result.runtimeType);
      final items = response.result ?? [];
      responseFamilys = items.whereType<FamilySmall>().toList();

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
        children: [
          Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: IntrinsicWidth(
              child: SegmentedButton<String>(
                showSelectedIcon: false,
                segments: _optionsList
                    .map(
                      (option) =>
                          ButtonSegment(value: option, label: Text(option)),
                    )
                    .toList(),
                selected: <String>{_selectedValue},
                onSelectionChanged: (Set<String> newSelection) {
                  setState(() {
                    _selectedValue = newSelection.first;
                  });
                  getResponse(); // will pick correct API automatically
                },
              ),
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

          if (!isLoading && !errorPresent && responseFamilys.isNotEmpty)
            Expanded(
              child: ListView.separated(
                itemCount: responseFamilys.length,
                itemBuilder: (BuildContext context, int index) {
                  return CustomListTileForFamilies(
                    family: responseFamilys[index],
                    onEdit: () async {
                      FamilySmall family = responseFamilys[index];
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              EditFamilyScreen(family: family),
                        ),
                      );
                      getResponse();
                    },
                    onMemberEdit: (Member member, String familyId) async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => EditFamilyMemberScreen(
                            member: member,
                            familyId: familyId,
                          ),
                        ),
                      );
                      getResponse();
                    },
                  );
                },
                separatorBuilder: (BuildContext context, int index) {
                  return SizedBox(height: 10);
                },
              ),
            ),
          if (responseFamilys.isEmpty && !isLoading && !errorPresent)
            Expanded(child: Center(child: Text("No families found."))),
        ],
      ),
    );
  }
}
