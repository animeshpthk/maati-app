import 'package:app_villagertracker/components/custom_list_tile_for_buildings.dart';
import 'package:app_villagertracker/components/custom_list_tile_for_plots.dart';
import 'package:app_villagertracker/models/building.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:logger/web.dart';

class CommunityFacilitiesScreen extends StatefulWidget {
  final String villageId;
  const CommunityFacilitiesScreen({required this.villageId, super.key});

  @override
  State<CommunityFacilitiesScreen> createState() =>
      _CommunityFacilitiesScreenState();
}

class _CommunityFacilitiesScreenState extends State<CommunityFacilitiesScreen> {
  late List<Building> responseBuildings = [];
  late List<Plot> responsePlots = [];
  String selectedCategory = 'buildings';
  bool isLoading = true;
  bool errorPresent = false;
  final logger = Logger();

  Future<void> getResponse() async {
    setState(() {
      isLoading = true;
      errorPresent = false;
    });

    try {
      if (selectedCategory == "buildings") {
        final response = await SingletonApiClient.apiClient
            .getBuildingsByVillageId(widget.villageId);

        final items = response.result?.items ?? [];
        responseBuildings = items.whereType<Building>().toList();

        responseBuildings.forEach((b) => logger.i(b.name));

        if (mounted) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(response.message)));
        }
      } else {
        final response = await SingletonApiClient.apiClient.getPlotByVillageId(
          widget.villageId,
        );
        logger.i(response.result.runtimeType);
        final items = response.result?.items ?? [];
        responsePlots = items.whereType<Plot>().toList();

        responsePlots.forEach((p) => logger.i(p.name));

        if (mounted) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(response.message)));
        }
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
    return Scaffold(
      appBar: AppBar(title: Text("Community Facilities")),
      body: Column(
        children: [
          SegmentedButton<String>(
            segments: const <ButtonSegment<String>>[
              ButtonSegment<String>(
                value: 'buildings',
                label: Text('Buildings'),
                icon: Icon(Icons.home_work),
              ),
              ButtonSegment<String>(
                value: 'plots',
                label: Text('Plots'),
                icon: Icon(Icons.landscape),
              ),
            ],
            selected: <String>{selectedCategory},
            onSelectionChanged: (Set<String> newSelection) {
              setState(() {
                selectedCategory = newSelection.first;
              });
              getResponse(); // will pick correct API automatically
            },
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

          if (!isLoading && !errorPresent)
            Expanded(
              child: ListView.separated(
                itemCount:
                    (selectedCategory == "buildings"
                            ? responseBuildings
                            : responsePlots)
                        .length,
                itemBuilder: (BuildContext context, int index) {
                  if (selectedCategory == "buildings") {
                    return CustomListTileForBuildings(
                      building: responseBuildings[index],
                      //heldBy: widget.heldBy,
                      onEdit: () {
                        //Meeting meeting = response[index];
                        //if (widget.heldBy == meeting.heldBy) {
                        //  Navigator.push(
                        //    context,
                        //    MaterialPageRoute(
                        //      builder: (context) => EditCommunityFacilitiesScreen(
                        //        meeting: meeting,
                        //        authUserId: widget.heldBy,
                        //      ),
                        //    ),
                        //  );
                        //} else {
                        //  null;
                        //}
                      },
                      onDelete: () {
                        //  Meeting meeting = response[index];
                        //  if (widget.heldBy == meeting.heldBy) {
                        //    showDialog(
                        //      context: context,
                        //      builder: (BuildContext context) {
                        //        return AlertDialog(
                        //          title: Text("Delete Meeting"),
                        //          content: Text(
                        //            "Are you sure you want to delete this meeting?\nMeeting ID: ${meeting.meetingId}",
                        //          ),
                        //          actions: [
                        //            TextButton(
                        //              onPressed: () async {
                        //                setState(() {
                        //                  isLoading = true;
                        //                  errorPresent = false;
                        //                });
                        //                Navigator.of(context).pop();
                        //                await SingletonApiClient.apiClient
                        //                    .deleteMeeting(meeting.meetingId!, {
                        //                      "heldBy": widget.heldBy,
                        //                    })
                        //                    .then((delresponse) {
                        //                      logger.i(delresponse.message);
                        //                      getResponse();
                        //                      if (context.mounted) {
                        //                        ScaffoldMessenger.of(
                        //                          context,
                        //                        ).showSnackBar(
                        //                          SnackBar(
                        //                            behavior:
                        //                                SnackBarBehavior.floating,
                        //                            duration: Duration(seconds: 2),
                        //                            content: Text(
                        //                              delresponse.message
                        //                                  .toString(),
                        //                            ),
                        //                          ),
                        //                        );
                        //                      }
                        //                    })
                        //                    .catchError((error) {
                        //                      if (error is DioException) {
                        //                        logger.e(
                        //                          error.error.toString(),
                        //                          error: error,
                        //                        );
                        //                        if (context.mounted) {
                        //                          ScaffoldMessenger.of(
                        //                            context,
                        //                          ).showSnackBar(
                        //                            SnackBar(
                        //                              content: Text(
                        //                                error.error.toString(),
                        //                              ),
                        //                            ),
                        //                          );
                        //                        }
                        //                      } else {
                        //                        if (context.mounted) {
                        //                          logger.e(
                        //                            error: error,
                        //                            "Unknown Error",
                        //                          );
                        //                          ScaffoldMessenger.of(
                        //                            context,
                        //                          ).showSnackBar(
                        //                            SnackBar(
                        //                              content: Text(
                        //                                "An Unexpected Exception Occured",
                        //                              ),
                        //                            ),
                        //                          );
                        //                        }
                        //                      }
                        //                    });
                        //              },
                        //              child: Text("Delete"),
                        //            ),
                        //            TextButton(
                        //              onPressed: () {
                        //                Navigator.of(context).pop();
                        //              },
                        //              child: Text("Cancel"),
                        //            ),
                        //          ],
                        //          icon: Icon(Icons.warning),
                        //        );
                        //      },
                        //    );
                        //  } else {
                        //    null;
                        //  }
                      },
                    );
                  } else {
                    return CustomListTileForPlots(
                      plot: responsePlots[index],
                      //heldBy: widget.heldBy,
                      onEdit: () {
                        //Meeting meeting = response[index];
                        //if (widget.heldBy == meeting.heldBy) {
                        //  Navigator.push(
                        //    context,
                        //    MaterialPageRoute(
                        //      builder: (context) => EditCommunityFacilitiesScreen(
                        //        meeting: meeting,
                        //        authUserId: widget.heldBy,
                        //      ),
                        //    ),
                        //  );
                        //} else {
                        //  null;
                        //}
                      },
                      onDelete: () {
                        //  Meeting meeting = response[index];
                        //  if (widget.heldBy == meeting.heldBy) {
                        //    showDialog(
                        //      context: context,
                        //      builder: (BuildContext context) {
                        //        return AlertDialog(
                        //          title: Text("Delete Meeting"),
                        //          content: Text(
                        //            "Are you sure you want to delete this meeting?\nMeeting ID: ${meeting.meetingId}",
                        //          ),
                        //          actions: [
                        //            TextButton(
                        //              onPressed: () async {
                        //                setState(() {
                        //                  isLoading = true;
                        //                  errorPresent = false;
                        //                });
                        //                Navigator.of(context).pop();
                        //                await SingletonApiClient.apiClient
                        //                    .deleteMeeting(meeting.meetingId!, {
                        //                      "heldBy": widget.heldBy,
                        //                    })
                        //                    .then((delresponse) {
                        //                      logger.i(delresponse.message);
                        //                      getResponse();
                        //                      if (context.mounted) {
                        //                        ScaffoldMessenger.of(
                        //                          context,
                        //                        ).showSnackBar(
                        //                          SnackBar(
                        //                            behavior:
                        //                                SnackBarBehavior.floating,
                        //                            duration: Duration(seconds: 2),
                        //                            content: Text(
                        //                              delresponse.message
                        //                                  .toString(),
                        //                            ),
                        //                          ),
                        //                        );
                        //                      }
                        //                    })
                        //                    .catchError((error) {
                        //                      if (error is DioException) {
                        //                        logger.e(
                        //                          error.error.toString(),
                        //                          error: error,
                        //                        );
                        //                        if (context.mounted) {
                        //                          ScaffoldMessenger.of(
                        //                            context,
                        //                          ).showSnackBar(
                        //                            SnackBar(
                        //                              content: Text(
                        //                                error.error.toString(),
                        //                              ),
                        //                            ),
                        //                          );
                        //                        }
                        //                      } else {
                        //                        if (context.mounted) {
                        //                          logger.e(
                        //                            error: error,
                        //                            "Unknown Error",
                        //                          );
                        //                          ScaffoldMessenger.of(
                        //                            context,
                        //                          ).showSnackBar(
                        //                            SnackBar(
                        //                              content: Text(
                        //                                "An Unexpected Exception Occured",
                        //                              ),
                        //                            ),
                        //                          );
                        //                        }
                        //                      }
                        //                    });
                        //              },
                        //              child: Text("Delete"),
                        //            ),
                        //            TextButton(
                        //              onPressed: () {
                        //                Navigator.of(context).pop();
                        //              },
                        //              child: Text("Cancel"),
                        //            ),
                        //          ],
                        //          icon: Icon(Icons.warning),
                        //        );
                        //      },
                        //    );
                        //  } else {
                        //    null;
                        //  }
                      },
                    );
                  }
                },
                separatorBuilder: (BuildContext context, int index) {
                  return SizedBox(height: 10);
                },
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          //await Navigator.pushNamed(context, '/add_meeting');
          //getResponse();
        },
        child: Icon(Icons.add),
      ),
    );
  }
}
