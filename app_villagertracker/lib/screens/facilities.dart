import 'package:app_villagertracker/components/custom_list_tile_for_facility.dart';
import 'package:app_villagertracker/models/facilities.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:flutter/material.dart';

class ViewFacilityScreen extends StatefulWidget {
  final String villageId;
  const ViewFacilityScreen({required this.villageId, super.key});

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
    return Scaffold(
      appBar: AppBar(title: Text("Facilities")),
      body: Padding(
        padding: EdgeInsets.all(30),
        child: FutureBuilder(
          future: _getfacilities(),
          builder: (c, s) {
            if (s.connectionState == ConnectionState.done && s.hasData) {
              return ListView.builder(
                itemCount: s.data!.length,
                itemBuilder: (a, b) {
                  return FacilityListTile(facility: s.data![b], onTap: () {});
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
