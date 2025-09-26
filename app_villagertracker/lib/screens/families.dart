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

  Future<void> getResponse() async {
    setState(() {
      isLoading = true;
      errorPresent = false;
    });

    try {
      final response = await SingletonApiClient.apiClient
          .getBeneficiariesByVillageId(widget.villageId, null);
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
    getResponse();
  }

  @override
  Widget build(BuildContext context) {
    AppLocalizations? loc = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(loc?.families ?? "Families")),
      body: Column(
        children: [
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

          if (!isLoading && !errorPresent)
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
                    onMemberEdit: () async {
                      FamilySmall family = responseFamilys[index];
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              EditFamilyMemberScreen(family: family),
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
        ],
      ),
    );
  }
}
