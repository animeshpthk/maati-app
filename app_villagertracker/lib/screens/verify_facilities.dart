import 'package:app_villagertracker/components/add_meeting_form/documents_field.dart';
import 'package:app_villagertracker/components/add_meeting_form/note_field.dart';
import 'package:app_villagertracker/components/add_meeting_form/photos_field.dart';
import 'package:app_villagertracker/components/custom_list_tile_for_facility_verifications.dart';
import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:app_villagertracker/main.dart';
import 'package:app_villagertracker/models/facilities.dart';
import 'package:app_villagertracker/models/user.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:app_villagertracker/services/secure_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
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
  String _searchText = "";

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
            _searchText,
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

  @override
  void dispose() {
    _pagingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final int userStatus = context.watch<AccessLevelProvider>().accessLevel;
    final loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(loc?.verifyFacilities ?? "Verify Facility")),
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
            //           _pagingController.refresh();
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
                  SearchBar(
                    hintText:
                        loc?.searchFacilities ??
                        "Search Facility Verifications",
                    leading: const Icon(Icons.search),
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
                  if (userStatus == 1)
                    ElevatedButton.icon(
                      onPressed: () async {
                        await _openFacilityVerificationForm();
                        _pagingController.refresh();
                      },
                      icon: const Icon(Icons.add),
                      label: Text(
                        loc?.newFacilityVerification ??
                            "New Facility Verification",
                      ),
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
                    builderDelegate:
                        PagedChildBuilderDelegate<FacilityVerification>(
                          firstPageProgressIndicatorBuilder: (context) =>
                              const Center(child: CircularProgressIndicator()),
                          itemBuilder: (context, facv, index) {
                            return CustomListTileForFacilityVerifications(
                              facv: facv,
                              userId: widget.userId,
                              refresh: () => _pagingController.refresh(),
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
                                      onPressed: () =>
                                          _pagingController.refresh(),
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

  Future<void> _openFacilityVerificationForm() async {
    final formKey = GlobalKey<FormState>();
    String name = "";
    String comments = "";
    List<String> urls = [];
    List<String> urlsPhotos = [];

    User? user = await AuthStorage.instance.getUser();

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
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  "Submit Facility Verification",
                  style: Theme.of(sContext).textTheme.headlineSmall,
                ),
                const SizedBox(height: 40),
                Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        decoration: const InputDecoration(
                          labelText: "Headline",
                          border: OutlineInputBorder(),
                        ),
                        validator: (val) =>
                            val == null || val.isEmpty ? "Required" : null,
                        onSaved: (value) => setState(() {
                          name = value!.trim();
                        }),
                      ),
                      const SizedBox(height: 12),
                      NoteField(
                        required: true,
                        maxLength: 500,
                        onSaved: (val) => setState(() {
                          comments = val!.trim();
                        }),
                      ),
                      const SizedBox(height: 12),
                      PhotosField(
                        allowGallery: false,
                        onChanged: (changedUrls) => {
                          setState(() {
                            urlsPhotos = changedUrls;
                          }),
                        },
                      ),
                      const SizedBox(height: 12),
                      DocumentsField(
                        onChanged: (changedUrls) => {
                          setState(() {
                            urls = changedUrls;
                          }),
                        },
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () async {
                          if (formKey.currentState?.validate() ?? false) {
                            formKey.currentState!.save();
                            final action = FacilityVerificationPayload(
                              userId: user!.userId,
                              docs: urls + urlsPhotos,
                              facilityId: widget.facilityId,
                              villageId: widget.villageId,
                              notes: comments,
                              name: name,
                            );

                            try {
                              await SingletonApiClient.apiClient
                                  .insertFacilityVerification(payload: action);
                              if (sContext.mounted) {
                                Navigator.pop(sContext, true);
                                ScaffoldMessenger.of(sContext).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "Facility Verification submitted!",
                                    ),
                                  ),
                                );
                              }
                            } catch (err) {
                              if (sContext.mounted) {
                                ScaffoldMessenger.of(sContext).showSnackBar(
                                  SnackBar(content: Text("Error: $err")),
                                );
                              }
                            }
                          }
                        },
                        child: const Text("Submit"),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
    }
  }
}
