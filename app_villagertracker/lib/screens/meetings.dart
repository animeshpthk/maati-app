import 'package:app_villagertracker/components/custom_list_tile_for_meetings.dart';
import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:app_villagertracker/models/api_response.dart';
import 'package:app_villagertracker/models/meeting.dart';
import 'package:app_villagertracker/screens/edit_meeting.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:app_villagertracker/theme/theme.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:go_router/go_router.dart';

class MeetingScreen extends StatefulWidget {
  final String heldBy;
  final String villageId;
  const MeetingScreen({
    required this.heldBy,
    required this.villageId,
    super.key,
  });

  @override
  State<MeetingScreen> createState() => _MeetingScreenState();
}

class _MeetingScreenState extends State<MeetingScreen> {
  late List<Meeting> response = <Meeting>[];
  List<Meeting> filteredresponse = <Meeting>[];
  String _searchText = "";
  bool _filterEnabled = false;
  bool isLoading = true;
  bool errorPresent = false;
  AppLogger logger = AppLogger();

  void getResponse() async {
    setState(() {
      isLoading = true;
      errorPresent = false;
    });

    SingletonApiClient.apiClient
        .getMeetingsByVillageId(widget.villageId)
        .then((value) {
          setState(() {
            response = value.result?.toList() ?? [];
            filteredresponse = response;
            isLoading = false;
          });

          value.result?.forEach((meet) => logger.i(meet.heldBy));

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

  List<Meeting> getList() {
    filteredresponse = _filterEnabled
        ? response
              .where((meeting) => meeting.heldBy == widget.heldBy)
              .toList()
              .where(
                (meeting) =>
                    meeting.meetingId!.toLowerCase().contains(_searchText) ||
                    meeting.venue.toLowerCase().contains(_searchText) ||
                    (meeting.notes != null &&
                        meeting.notes!.toLowerCase().contains(_searchText)),
              )
              .toList()
        : response
              .where(
                (meeting) =>
                    meeting.meetingId!.toLowerCase().contains(_searchText) ||
                    meeting.venue.toLowerCase().contains(_searchText) ||
                    (meeting.notes != null &&
                        meeting.notes!.toLowerCase().contains(_searchText)),
              )
              .toList();
    return filteredresponse;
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
      appBar: AppBar(title: Text(loc?.meetings ?? "Meetings")),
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
                  child: SearchBar(
                    hintText: "Search Meetings",
                    leading: Icon(Icons.search),
                    padding: const WidgetStatePropertyAll<EdgeInsets>(
                      EdgeInsets.symmetric(horizontal: 16.0),
                    ),
                    onChanged: (text) {
                      setState(() {
                        _searchText = text.toLowerCase().trim();
                        filteredresponse = getList();
                      });
                    },
                  ),
                ),
                FilterChip(
                  labelPadding: EdgeInsets.symmetric(horizontal: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(50),
                  ),
                  showCheckmark: false,
                  label: Text("Held by you"),
                  selected: _filterEnabled,
                  onSelected: (bool selected) {
                    setState(() {
                      _filterEnabled = selected;
                      filteredresponse = getList();
                    });
                  },
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: ElevatedButton.icon(
              onPressed: () async {
                await context.push(
                  '/add_meeting/${widget.villageId}/${widget.heldBy}',
                );
                getResponse();
              },
              icon: Icon(Icons.add),
              label: Text("Add Meeting"),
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

          if (!isLoading && !errorPresent)
            Expanded(
              child: ListView.separated(
                itemCount: (filteredresponse.length),
                itemBuilder: (BuildContext context, int index) {
                  return CustomListTileForMeetings(
                    meeting: filteredresponse[index],
                    heldBy: widget.heldBy,
                    onEdit: () {
                      Meeting meeting = filteredresponse[index];
                      if (widget.heldBy == meeting.heldBy) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => EditMeetingScreen(
                              meeting: meeting,
                              authUserId: widget.heldBy,
                            ),
                          ),
                        );
                      } else {
                        null;
                      }
                    },
                    onDelete: () {
                      Meeting meeting = filteredresponse[index];
                      if (widget.heldBy == meeting.heldBy) {
                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return AlertDialog(
                              title: Text("Delete Meeting"),
                              content: Text(
                                "Are you sure you want to delete this meeting?\nMeeting ID: ${meeting.meetingId}",
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () async {
                                    setState(() {
                                      isLoading = true;
                                      errorPresent = false;
                                    });
                                    Navigator.of(context).pop();
                                    await SingletonApiClient.apiClient
                                        .deleteMeeting(meeting.meetingId!, {
                                          "heldBy": widget.heldBy,
                                        })
                                        .then((delresponse) {
                                          logger.i(delresponse.message);
                                          getResponse();
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                behavior:
                                                    SnackBarBehavior.floating,
                                                duration: Duration(seconds: 2),
                                                content: Text(
                                                  delresponse.message
                                                      .toString(),
                                                ),
                                              ),
                                            );
                                          }
                                        })
                                        .catchError((error) {
                                          if (error is DioException) {
                                            logger.e(
                                              error.error.toString(),
                                              error: error,
                                            );
                                            if (context.mounted) {
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    error.error.toString(),
                                                  ),
                                                ),
                                              );
                                            }
                                          } else {
                                            if (context.mounted) {
                                              logger.e(
                                                error: error,
                                                "Unknown Error",
                                              );
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    "An Unexpected Exception Occured",
                                                  ),
                                                ),
                                              );
                                            }
                                          }
                                        });
                                  },
                                  child: Text("Delete"),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                  },
                                  child: Text("Cancel"),
                                ),
                              ],
                              icon: Icon(Icons.warning),
                            );
                          },
                        );
                      } else {
                        null;
                      }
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
