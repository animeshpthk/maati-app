import 'package:app_villagertracker/components/custom_list_tile_for_facility_verifications.dart';
import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:app_villagertracker/main.dart';
import 'package:app_villagertracker/models/facilities.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_smart_debouncer/flutter_smart_debouncer.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

class VerifyFacilityScreen extends StatefulWidget {
  final String villageId;
  final String userId;
  final String facilityId;
  const VerifyFacilityScreen({
    required this.villageId,
    required this.userId,
    required this.facilityId,
    super.key,
  });

  @override
  State<VerifyFacilityScreen> createState() => _VerifyFacilityScreenState();
}

class _VerifyFacilityScreenState extends State<VerifyFacilityScreen> {
  final searchDebouncer = Debouncer<void>(
    delay: const Duration(milliseconds: 300),
  );

  static const int _pageSize = 10;
  late final PagingController<int, FacilityVerification> _pagingController;
  final AppLogger logger = AppLogger();

  @override
  void initState() {
    super.initState();

    // New API: supply getNextPageKey and fetchPage (fetchPage returns Future<List<FacilityVerification>>)
    _pagingController = PagingController<int, FacilityVerification>(
      getNextPageKey: (state) =>
          state.lastPageIsEmpty ? null : state.nextIntPageKey,
      fetchPage: (pageKey) => _fetchPageList(pageKey),
    );
  }

  /// Fetch a single page of facvs. Return a List of FacilityVerifications.
  /// For 404 -> return empty list (end of pages).
  /// For first page failures -> return empty list (prevents initial error flash).
  /// For later page failures -> rethrow so Paged widgets show proper error.
  Future<List<FacilityVerification>> _fetchPageList(int pageKey) async {
    try {
      final responseP = await SingletonApiClient.apiClient
          .getFacilityVerificationsByFacilityId(
            widget.villageId,
            widget.facilityId,
            null,
            null,
            pageKey,
            _pageSize,
          );

      // Normal response → return items
      final items =
          responseP.result?.items.whereType<FacilityVerification>().toList() ??
          <FacilityVerification>[];
      return items;
    } on DioException catch (error) {
      // Treat 404 as "no more pages" → return empty list
      final status = error.response?.statusCode;
      logger.i("DioException fetching page $pageKey, status: $status");

      if (status == 404) {
        return <FacilityVerification>[];
      }

      // Avoid initial first-page error flash: return empty list for page 1 instead of throwing.
      if (pageKey == 1) {
        logger.w(
          "First page fetch failed (page 1). Returning empty list to avoid initial error flash. Error: ${error.error}",
        );
        return <FacilityVerification>[];
      }

      // Other errors on later pages should propagate (so UI shows error state).
      rethrow;
    } catch (error, st) {
      logger.e("Error fetching facvs", error: error, stackTrace: st);
      // For first page, avoid the flash — return empty list; otherwise rethrow.
      if (pageKey == 1) {
        return <FacilityVerification>[];
      }
      rethrow;
    }
  }

  void _onSearchOrFilterChanged() {
    // refresh will restart pagination (fetch page 1 again)
    _pagingController.refresh();
  }

  @override
  void dispose() {
    _pagingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final int userStatus = context.watch<AccessLevelProvider>().accessLevel;

    return Scaffold(
      appBar: AppBar(title: Text(loc?.cfacilities ?? "Verify Facility")),
      body: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Building type filter
            // Padding(
            //   padding: const EdgeInsets.symmetric(vertical: 20),
            //   child: Column(
            //     crossAxisAlignment: CrossAxisAlignment.stretch,
            //     spacing: 10,
            //     children: [
            //       Text(
            //         "Building type:",
            //         style: Theme.of(context).textTheme.headlineSmall,
            //       ),
            //       ChipMenu(
            //         initialSelectionIndex: 0,
            //         onSelected: (value) {
            //           selectedTypeId = value;
            //           _onSearchOrFilterChanged();
            //         },
            //         menuItemList:
            //             [('All', null)] +
            //             responseFacilityVerifications
            //                 .map((b) => (b.typeId.toString(), null))
            //                 .toList(),
            //       ),
            //     ],
            //   ),
            // ),

            // Search bar + New button
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                spacing: 20,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // SearchBar(
                  //   hintText: "Search FacilityVerifications",
                  //   leading: const Icon(Icons.search),
                  //   padding: const WidgetStatePropertyAll<EdgeInsets>(
                  //     EdgeInsets.symmetric(horizontal: 16.0),
                  //   ),
                  //   onChanged: (text) {
                  //     searchDebouncer(() {
                  //       _searchText = text.toLowerCase().trim();
                  //       _onSearchOrFilterChanged();
                  //     });
                  //   },
                  // ),
                  if (userStatus == 1)
                    ElevatedButton.icon(
                      onPressed: () async {
                        await context.push(
                          '/add_facv/${widget.villageId}/:userId',
                        );
                        _onSearchOrFilterChanged();
                      },
                      icon: const Icon(Icons.add),
                      label: const Text("New Facility Verification"),
                    ),
                ],
              ),
            ),

            // Paged List (infinite scroll)
            Expanded(
              child: PagingListener<int, FacilityVerification>(
                controller: _pagingController,
                builder: (context, state, fetchNextPage) {
                  return PagedListView<int, FacilityVerification>(
                    state: state,
                    fetchNextPage: fetchNextPage,
                    builderDelegate: PagedChildBuilderDelegate<FacilityVerification>(
                      firstPageProgressIndicatorBuilder: (context) =>
                          const Center(child: CircularProgressIndicator()),
                      itemBuilder: (context, facv, index) {
                        return CustomListTileForFacilityVerifications(
                          facv: facv,
                          userId: widget.userId,
                          onVerify: () async {
                            // await context.push(
                            //   '/community_facilities/facv_view/${widget.villageId}/${widget.userId}',
                            //   extra: facv,
                            // );
                            // _onSearchOrFilterChanged();
                          },
                          onEdit: () async {
                            //   await Navigator.push(
                            //     context,
                            //     MaterialPageRoute(
                            //       builder: (context) =>
                            //           EditFacilityVerificationScreen(facv: facv),
                            //     ),
                            //   );
                            //   _onSearchOrFilterChanged();
                          },
                          onDelete: () {
                            //   showDialog(
                            //     context: context,
                            //     builder: (BuildContext context) {
                            //       return AlertDialog(
                            //         title: const Text(
                            //           "Delete Facility Verification",
                            //         ),
                            //         content: Text(
                            //           "Are you sure you want to delete this facv?\nFacility Verification ID: ${facv.verificationId}",
                            //         ),
                            //         actions: [
                            //           TextButton(
                            //             onPressed: () async {
                            //               Navigator.of(context).pop();
                            //               try {
                            //                 final delresponse =
                            //                     await SingletonApiClient.apiClient
                            //                         .deleteFacilityVerification(
                            //                           verificationId:
                            //                               facv.verificationId,
                            //                           userId: {
                            //                             'userId': widget.userId,
                            //                           },
                            //                         );
                            //                 if (context.mounted) {
                            //                   ScaffoldMessenger.of(
                            //                     context,
                            //                   ).showSnackBar(
                            //                     SnackBar(
                            //                       behavior:
                            //                           SnackBarBehavior.floating,
                            //                       duration: const Duration(
                            //                         seconds: 2,
                            //                       ),
                            //                       content: Text(
                            //                         delresponse.message,
                            //                       ),
                            //                     ),
                            //                   );
                            //                 }
                            //                 _onSearchOrFilterChanged();
                            //               } catch (error) {
                            //                 if (error is DioException) {
                            //                   logger.e(
                            //                     error.error.toString(),
                            //                     error: error,
                            //                   );
                            //                   if (context.mounted) {
                            //                     ScaffoldMessenger.of(
                            //                       context,
                            //                     ).showSnackBar(
                            //                       SnackBar(
                            //                         content: Text(
                            //                           error.error.toString(),
                            //                         ),
                            //                       ),
                            //                     );
                            //                   }
                            //                 } else {
                            //                   logger.e(
                            //                     error: error,
                            //                     "Unknown Error",
                            //                   );
                            //                   if (context.mounted) {
                            //                     ScaffoldMessenger.of(
                            //                       context,
                            //                     ).showSnackBar(
                            //                       const SnackBar(
                            //                         content: Text(
                            //                           "An Unexpected Exception Occured",
                            //                         ),
                            //                       ),
                            //                     );
                            //                   }
                            //                 }
                            //               }
                            //             },
                            //             child: const Text("Delete"),
                            //           ),
                            //           TextButton(
                            //             onPressed: () {
                            //               Navigator.of(context).pop();
                            //             },
                            //             child: const Text("Cancel"),
                            //           ),
                            //         ],
                            //         icon: const Icon(Icons.warning),
                            //       );
                            //     },
                            //   );
                          },
                        );
                      },
                      newPageProgressIndicatorBuilder: (_) =>
                          const Center(child: CircularProgressIndicator()),
                      noItemsFoundIndicatorBuilder: (_) => const Center(
                        child: Text("No Facility Verifications found."),
                      ),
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
                    ),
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
