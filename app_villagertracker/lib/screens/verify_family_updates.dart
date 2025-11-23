import 'package:app_villagertracker/components/add_family_update_form.dart';
import 'package:app_villagertracker/components/custom_list_tile_for_family_updates.dart';
import 'package:app_villagertracker/main.dart';
import 'package:app_villagertracker/models/family.dart';
import 'package:app_villagertracker/models/family_update.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class VerifyFamilyUpdateScreen extends StatefulWidget {
  final String familyId;
  final String userId;
  final String villageId;
  final String? currentStage;
  final String? currentStageName;
  final Family family;
  const VerifyFamilyUpdateScreen({
    required this.familyId,
    required this.userId,
    required this.villageId,
    this.currentStage,
    this.currentStageName,
    required this.family,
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
        .getFamilyUpdates(
          widget.villageId,
          widget.familyId,
          widget.userId,
          widget.currentStage,
          null,
          null,
        )
        .then((value) {
          setState(() {
            response = value.result?.items.toList() ?? [];
            isLoading = false;
          });

          value.result?.items.forEach((update) => logger.i(update.updateId));

          // Sort for stage priority
          response.sort((a, b) {
            int userstat = Provider.of<AccessLevelProvider>(
              context,
              listen: false,
            ).accessLevel;
            if (a.status == b.status) return 0;
            if (a.status == userstat - 1) return -1;
            return 1;
          });
          response.sort((a, b) {
            if (a.status == b.status) return 0;
            if (a.status == 4) return 1;
            return -1;
          });

          if (mounted) {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(value.message.toString())));
          }
        })
        .catchError((error, stacktrace) {
          setState(() {
            isLoading = false;
            errorPresent = true;
          });
          if (error is DioException) {
            logger.e(error.response, error: error);
            if (mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(error.error.toString())));
            }
          } else {
            logger.e(error: error, "Unknown Error", stackTrace: stacktrace);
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

  Future<void> viewUpdatesPage() async {
    if (context.mounted) {
      return showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (sContext) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(sContext).viewInsets.bottom + 30,
              left: 30,
              right: 30,
              top: 30,
            ),
            child: ListView(
              children: [
                Text(
                  "Add Family Update",
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                SizedBox(height: 20),
                AddFamilyUpdateForm(
                  family: widget.family,
                  optionStage: widget.currentStage ?? "",
                  userId: widget.userId,
                ),
              ],
            ),
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final scale = (screenWidth / 400).clamp(0.85, 1.3);

    int accessLevel = context.watch<AccessLevelProvider>().accessLevel;

    final horizontalPadding = 24.0 * scale;
    final verticalPadding = 16.0 * scale;
    final spacing = 16.0 * scale;

    return Scaffold(
      appBar: AppBar(
        title: Text("Family Updates", style: TextStyle(fontSize: 20 * scale)),
        toolbarHeight: 56 * scale,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding,
          vertical: verticalPadding,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (accessLevel == 1)
              Padding(
                padding: EdgeInsets.only(bottom: spacing),
                child: ElevatedButton.icon(
                  icon: Icon(Icons.add),
                  label: Text(
                    "Add Family Update",
                    style: TextStyle(fontSize: 16 * scale),
                  ),
                  onPressed: () async {
                    await viewUpdatesPage();
                    getResponse();
                  },
                ),
              ),

            // Main body
            Expanded(
              child: Builder(
                builder: (_) {
                  if (isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (errorPresent) {
                    return Center(
                      child: Icon(
                        Icons.warning,
                        size: 150 * scale,
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withValues(alpha: 0.15),
                      ),
                    );
                  }

                  return ListView.separated(
                    itemCount: response.length,
                    itemBuilder: (context, index) {
                      return CustomListTileForFamilyUpdates(
                        update: response[index],
                        familyId: widget.familyId,
                        userId: widget.userId,
                        refresh: getResponse,
                        currentStageName: widget.currentStageName,
                      );
                    },
                    separatorBuilder: (_, __) => SizedBox(height: 12 * scale),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
