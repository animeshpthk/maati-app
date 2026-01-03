import 'package:app_villagertracker/components/custom_list_tile_for_meetings.dart';
import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:app_villagertracker/models/meeting.dart';
import 'package:app_villagertracker/screens/edit_meeting.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:flutter_smart_debouncer/flutter_smart_debouncer.dart';
import 'package:go_router/go_router.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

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
  final searchDebouncer = Debouncer<void>(
    delay: const Duration(milliseconds: 300),
  );

  static const int _pageSize = 10;
  late final PagingController<int, Meeting> _pagingController;
  late List<Meeting> response = <Meeting>[];

  List<Meeting> filteredresponse = <Meeting>[];
  String _searchText = "";
  bool _filterEnabled = false;
  AppLogger logger = AppLogger();

  @override
  void initState() {
    super.initState();
    _pagingController = PagingController<int, Meeting>(
      getNextPageKey: (state) =>
          state.lastPageIsEmpty ? null : state.nextIntPageKey,
      fetchPage: (pageKey) => _fetchPageList(pageKey),
    );
  }

  Future<List<Meeting>> _fetchPageList(int pageKey) async {
    try {
      final responseP = await SingletonApiClient.apiClient
          .getMeetingsByVillageId(
            widget.villageId,
            null,
            null,
            _searchText,
            _filterEnabled ? widget.heldBy : null,
            pageKey,
            _pageSize,
          );

      // Normal response → return items
      final items =
          responseP.result?.items.whereType<Meeting>().toList() ?? <Meeting>[];
      return items;
    } on DioException catch (error) {
      // Treat 404 as "no more pages" → return empty list
      final status = error.response?.statusCode;
      logger.i("DioException fetching page $pageKey, status: $status");

      if (status == 404) {
        return <Meeting>[];
      }

      // Avoid initial first-page error flash: return empty list for page 1 instead of throwing.
      if (pageKey == 1) {
        logger.w(
          "First page fetch failed (page 1). Returning empty list to avoid initial error flash. Error: ${error.error}",
        );
        return <Meeting>[];
      }

      // Other errors on later pages should propagate (so UI shows error state).
      rethrow;
    } catch (error, st) {
      logger.e("Error fetching plots", error: error, stackTrace: st);
      // For first page, avoid the flash — return empty list; otherwise rethrow.
      if (pageKey == 1) {
        return <Meeting>[];
      }
      rethrow;
    }
  }

  @override
  void dispose() {
    _pagingController.dispose();
    super.dispose();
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
                  flex: 2,
                  child: SearchBar(
                    hintText: loc?.searchMeetings ?? "Search Meetings",
                    leading: Icon(Icons.search),
                    padding: const WidgetStatePropertyAll<EdgeInsets>(
                      EdgeInsets.symmetric(horizontal: 16.0),
                    ),
                    onChanged: (text) {
                      searchDebouncer(() {
                        _searchText = text.toLowerCase().trim();
                        _pagingController.refresh();
                      });
                    },
                  ),
                ),
                Expanded(
                  child: FilterChip(
                    labelPadding: EdgeInsets.symmetric(horizontal: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(50),
                    ),
                    showCheckmark: false,
                    label: Text(loc?.heldByYou ?? "Held by you"),
                    selected: _filterEnabled,
                    onSelected: (bool selected) {
                      setState(() {
                        _filterEnabled = selected;
                        _pagingController.refresh();
                      });
                    },
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: ElevatedButton.icon(
              onPressed: () async {
                await context.push(
                  '/add_meeting/${widget.villageId}/${widget.heldBy}',
                );
                _pagingController.refresh();
              },
              icon: Icon(Icons.add),
              label: Text("${loc?.add ?? "Add"} ${loc?.meetings ?? 'Meeting'}"),
            ),
          ),

          Expanded(
            child: PagingListener(
              controller: _pagingController,
              builder: (context, state, fetchNextPage) {
                return PagedListView.separated(
                  state: state,
                  fetchNextPage: fetchNextPage,
                  separatorBuilder: (BuildContext context, int index) {
                    return SizedBox(height: 10);
                  },
                  builderDelegate: PagedChildBuilderDelegate<Meeting>(
                    newPageProgressIndicatorBuilder: (_) =>
                        const Center(child: CircularProgressIndicator()),
                    noItemsFoundIndicatorBuilder: (_) =>
                        const Center(child: Text("No Meetings found.")),
                    firstPageErrorIndicatorBuilder: (_) =>
                        // keep subtle to avoid flash; user can still pull to retry
                        Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.error_outline, size: 48),
                              const SizedBox(height: 8),
                              TextButton(
                                onPressed: () => _pagingController.refresh(),
                                child: const Text("Retry"),
                              ),
                            ],
                          ),
                        ),
                    itemBuilder: (context, meeting, index) {
                      return CustomListTileForMeetings(
                        meeting: meeting,
                        heldBy: widget.heldBy,
                        onEdit: () {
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
                                        Navigator.of(context).pop();
                                        await SingletonApiClient.apiClient
                                            .deleteMeeting(meeting.meetingId!, {
                                              "heldBy": widget.heldBy,
                                            })
                                            .then((delresponse) {
                                              logger.i(delresponse.message);
                                              _pagingController.refresh();
                                              if (context.mounted) {
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  SnackBar(
                                                    behavior: SnackBarBehavior
                                                        .floating,
                                                    duration: Duration(
                                                      seconds: 2,
                                                    ),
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
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
