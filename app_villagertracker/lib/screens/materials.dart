import 'package:app_villagertracker/components/auth_guard.dart';
import 'package:app_villagertracker/components/custom_list_tile_for_material.dart';
import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:app_villagertracker/models/materials.dart' as mx;
import 'package:app_villagertracker/screens/verify_materials.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:flutter/material.dart';

class ViewMaterialScreen extends StatefulWidget {
  final String type;
  final String villageId;
  final String userId;
  const ViewMaterialScreen({
    required this.type,
    required this.villageId,
    required this.userId,
    super.key,
  });

  @override
  State<ViewMaterialScreen> createState() => _ViewMaterialScreenState();
}

class _ViewMaterialScreenState extends State<ViewMaterialScreen> {
  AppLogger logger = AppLogger();
  Future<List<mx.Material>> _getmaterials() async {
    try {
      final response = await SingletonApiClient.apiClient.getMaterials();

      return response.result!.items;
    } catch (e, st) {
      logger.e("Failed to fetch materials: $e", stackTrace: st);
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.type == 'house'
              ? loc?.houseMaterials ?? "House Materials"
              : loc?.communityFacilityMaterials ??
                    "Community Facility Materials",
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(30),
        child: FutureBuilder(
          future: _getmaterials(),
          builder: (c, s) {
            if (s.connectionState == ConnectionState.done && s.hasData) {
              return ListView.builder(
                itemCount: s.data!.length,
                itemBuilder: (a, b) {
                  return MaterialListTile(
                    material: s.data![b],
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => AuthGuard(
                            child: VerifyMaterialScreen(
                              type: widget.type,
                              villageId: widget.villageId,
                              userId: widget.userId,
                              materialId: s.data![b].materialId,
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              );
            }
            return Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }
}
