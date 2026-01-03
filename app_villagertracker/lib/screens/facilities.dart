import 'package:app_villagertracker/components/auth_guard.dart';
import 'package:app_villagertracker/components/custom_list_tile_for_facility.dart';
import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:app_villagertracker/models/facilities.dart';
import 'package:app_villagertracker/screens/verify_facilities.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:flutter/material.dart';

class ViewFacilityScreen extends StatefulWidget {
  final String villageId;
  final String userId;
  const ViewFacilityScreen({
    required this.villageId,
    required this.userId,
    super.key,
  });

  @override
  State<ViewFacilityScreen> createState() => _ViewFacilityScreenState();
}

class _ViewFacilityScreenState extends State<ViewFacilityScreen> {
  AppLogger logger = AppLogger();
  Future<List<Facility>> _getfacilities() async {
    try {
      final response = await SingletonApiClient.apiClient.getFacilities();

      return response.result!.items;
    } catch (e, st) {
      logger.e("Failed to fetch facilities: $e", stackTrace: st);
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(loc?.facilities ?? "Facilities")),
      body: Padding(
        padding: EdgeInsets.all(30),
        child: FutureBuilder(
          future: _getfacilities(),
          builder: (c, s) {
            if (s.connectionState == ConnectionState.done && s.hasData) {
              return ListView.builder(
                itemCount: s.data!.length,
                itemBuilder: (a, b) {
                  return FacilityListTile(
                    facility: s.data![b],
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => AuthGuard(
                            child: VerifyFacilityScreen(
                              villageId: widget.villageId,
                              userId: widget.userId,
                              facilityId: s.data![b].facilityId,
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
