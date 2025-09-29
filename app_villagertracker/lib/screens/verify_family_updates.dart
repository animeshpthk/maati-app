import 'package:app_villagertracker/components/custom_list_tile_for_family_updates.dart';
import 'package:app_villagertracker/models/family_update.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:app_villagertracker/services/logger.dart';

class VerifyFamilyUpdateScreen extends StatefulWidget {
  final String familyId;
  final String userId;
  const VerifyFamilyUpdateScreen({
    required this.familyId,
    required this.userId,
    super.key,
  });

  @override
  State<VerifyFamilyUpdateScreen> createState() =>
      _VerifyFamilyUpdateScreenState();
}

class _VerifyFamilyUpdateScreenState extends State<VerifyFamilyUpdateScreen> {
  late List<FamilyUpdate> response = <FamilyUpdate>[];
  bool isLoading = true;
  bool errorPresent = false;
  AppLogger logger = AppLogger();

  void getResponse() async {
    setState(() {
      isLoading = true;
      errorPresent = false;
    });
    await SingletonApiClient.apiClient
        .getFamilyUpdates(widget.familyId)
        .then((value) {
          setState(() {
            response = value.result?.items.toList() ?? [];
            isLoading = false;
          });

          value.result?.items.forEach((update) => logger.i(update.updateId));

          if (mounted) {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(value.message.toString())));
          }
        })
        .catchError((error) {
          setState(() {
            isLoading = false;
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
                const SnackBar(
                  content: Text("An Unexpected Exception Occured"),
                ),
              );
            }
          }
        });
  }

  @override
  void initState() {
    super.initState();
    getResponse();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Family Updates")),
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
                itemCount: response.length,
                itemBuilder: (BuildContext context, int index) {
                  return CustomListTileForFamilyUpdates(
                    update: response[index],
                    familyId: widget.familyId,
                    userId: widget.userId,
                    refresh: () {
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
