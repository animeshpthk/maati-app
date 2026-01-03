import 'package:app_villagertracker/components/add_meeting_form/documents_field.dart';
import 'package:validators/sanitizers.dart';
import 'package:validators/validators.dart';
import 'package:app_villagertracker/components/add_meeting_form/note_field.dart';
import 'package:app_villagertracker/components/add_meeting_form/photos_field.dart';
import 'package:app_villagertracker/components/custom_list_tile_for_material_verifications.dart';
import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:app_villagertracker/main.dart';
import 'package:app_villagertracker/models/materials.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:app_villagertracker/services/secure_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_smart_debouncer/flutter_smart_debouncer.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

class VerifyMaterialScreen extends StatefulWidget {
  final String type;
  final String villageId;
  final String userId;
  final String materialId;
  const VerifyMaterialScreen({
    required this.type,
    required this.villageId,
    required this.userId,
    required this.materialId,
    super.key,
  });

  @override
  State<VerifyMaterialScreen> createState() => _VerifyMaterialScreenState();
}

class _VerifyMaterialScreenState extends State<VerifyMaterialScreen> {
  final searchDebouncer = Debouncer<void>(
    delay: const Duration(milliseconds: 300),
  );

  String _searchText = "";

  static const int _pageSize = 10;
  late final PagingController<int, MaterialVerification> _pagingController;
  final AppLogger logger = AppLogger();

  @override
  void initState() {
    super.initState();

    // New API: supply getNextPageKey and fetchPage (fetchPage returns Future<List<MaterialVerification>>)
    _pagingController = PagingController<int, MaterialVerification>(
      getNextPageKey: (state) =>
          state.lastPageIsEmpty ? null : state.nextIntPageKey,
      fetchPage: (pageKey) => _fetchPageList(pageKey),
    );
  }

  /// Fetch a single page of facvs. Return a List of MaterialVerifications.
  /// For 404 -> return empty list (end of pages).
  /// For first page failures -> return empty list (prevents initial error flash).
  /// For later page failures -> rethrow so Paged widgets show proper error.
  Future<List<MaterialVerification>> _fetchPageList(int pageKey) async {
    try {
      final responseP = await SingletonApiClient.apiClient
          .getMaterialVerificationByMaterialId(
            widget.villageId,
            widget.materialId,
            widget.type,
            null,
            null,
            pageKey,
            _pageSize,
            _searchText,
          );

      // Normal response → return items
      final items =
          responseP.result?.items.whereType<MaterialVerification>().toList() ??
          <MaterialVerification>[];
      return items;
    } on DioException catch (error) {
      // Treat 404 as "no more pages" → return empty list
      final status = error.response?.statusCode;
      logger.i("DioException fetching page $pageKey, status: $status");

      if (status == 404) {
        return <MaterialVerification>[];
      }

      // Avoid initial first-page error flash: return empty list for page 1 instead of throwing.
      if (pageKey == 1) {
        logger.w(
          "First page fetch failed (page 1). Returning empty list to avoid initial error flash. Error: ${error.error}",
        );
        return <MaterialVerification>[];
      }

      // Other errors on later pages should propagate (so UI shows error state).
      rethrow;
    } catch (error, st) {
      logger.e("Error fetching facvs", error: error, stackTrace: st);
      // For first page, avoid the flash — return empty list; otherwise rethrow.
      if (pageKey == 1) {
        return <MaterialVerification>[];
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
    final loc = AppLocalizations.of(context);
    final int userStatus = context.watch<AccessLevelProvider>().accessLevel;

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
            //             responseMaterialVerifications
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
                        loc?.searchMaterialVerifications ??
                        "Search Material Verifications",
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
                        await _openMaterialVerificationForm();
                        _pagingController.refresh();
                      },
                      icon: const Icon(Icons.add),
                      label: Text(
                        loc?.newMaterialVerification ??
                            "New Material Verification",
                      ),
                    ),
                ],
              ),
            ),

            // Paged List (infinite scroll)
            Expanded(
              child: PagingListener<int, MaterialVerification>(
                controller: _pagingController,
                builder: (context, state, fetchNextPage) {
                  return PagedListView<int, MaterialVerification>(
                    state: state,
                    fetchNextPage: fetchNextPage,
                    builderDelegate:
                        PagedChildBuilderDelegate<MaterialVerification>(
                          firstPageProgressIndicatorBuilder: (context) =>
                              const Center(child: CircularProgressIndicator()),
                          itemBuilder: (context, facv, index) {
                            return CustomListTileForMaterialVerifications(
                              matv: facv,
                              userId: widget.userId,
                              refresh: () => _pagingController.refresh(),
                            );
                          },
                          newPageProgressIndicatorBuilder: (_) =>
                              const Center(child: CircularProgressIndicator()),
                          noItemsFoundIndicatorBuilder: (_) => const Center(
                            child: Text("No Material Verifications found."),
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

  Future<void> _openMaterialVerificationForm() async {
    final formKey = GlobalKey<FormState>();
    String comments = "";
    String name = "";
    String qty = "";
    String unit = "";
    List<String> urls = [];
    List<String> urlsPics = [];

    final user = await AuthStorage.instance.getUser();

    if (!mounted) return;

    await showModalBottomSheet<bool>(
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
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    "Submit Material Verification",
                    style: Theme.of(sContext).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 24),

                  TextFormField(
                    maxLength: 50,
                    decoration: const InputDecoration(
                      labelText: "Headline",
                      border: OutlineInputBorder(),
                    ),
                    validator: (val) =>
                        val == null || val.isEmpty ? "Required" : null,
                    onSaved: (value) => name = value!.trim(),
                  ),
                  const SizedBox(height: 12),

                  // Comments
                  NoteField(
                    maxLength: 500,
                    onSaved: (val) => comments = val!.trim(),
                    required: true,
                  ),
                  const SizedBox(height: 12),

                  // Quantity
                  TextFormField(
                    keyboardType: TextInputType.numberWithOptions(
                      signed: false,
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: "Quantity",
                      border: OutlineInputBorder(),
                    ),
                    validator: (val) => val == null || val.isEmpty
                        ? "Required"
                        : toFloat(val).isNaN || toFloat(val) <= 0
                        ? "Must be a number"
                        : null,
                    onSaved: (value) => qty = value!.trim(),
                  ),
                  const SizedBox(height: 12),

                  // Unit
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: "Unit",
                      border: OutlineInputBorder(),
                    ),
                    validator: (val) =>
                        val == null || val.isEmpty ? "Required" : null,
                    onSaved: (value) => unit = value!.trim(),
                  ),
                  const SizedBox(height: 12),

                  // Documents
                  PhotosField(
                    allowGallery: false,
                    onChanged: (changedUrls) {
                      urlsPics = changedUrls;
                    },
                  ),
                  const SizedBox(height: 12),

                  // Documents
                  DocumentsField(
                    onChanged: (changedUrls) {
                      urls = changedUrls;
                    },
                  ),
                  const SizedBox(height: 16),

                  ElevatedButton(
                    onPressed: () async {
                      logger.i("➡ Submit button pressed");

                      if (!(formKey.currentState?.validate() ?? false)) {
                        logger.i("❌ Form validation failed");
                        return;
                      }

                      formKey.currentState!.save();
                      logger.i(
                        "✔ Form valid → qty: $qty, unit: $unit, urls: ${urls.length}",
                      );

                      final payload = MaterialVerificationPayload(
                        name: name,
                        type: widget.type,
                        userId: user!.userId,
                        docs: urls + urlsPics,
                        materialId: widget.materialId,
                        qty: qty,
                        unit: unit,
                        villageId: widget.villageId,
                        notes: comments,
                      );
                      logger.i(payload.toJson());

                      try {
                        logger.i("🚀 Sending API request...");
                        await SingletonApiClient.apiClient
                            .insertMaterialVerification(payload: payload);
                        logger.i(
                          "✅ API success — Material verification submitted",
                        );

                        if (sContext.mounted) {
                          Navigator.pop(sContext, true);
                          ScaffoldMessenger.of(sContext).showSnackBar(
                            const SnackBar(
                              content: Text("Material Verification submitted!"),
                            ),
                          );
                        }
                      } on DioException catch (err, st) {
                        logger.e(
                          "DioException during submission",
                          error: err,
                          stackTrace: st,
                        );
                        if (sContext.mounted) {
                          ScaffoldMessenger.of(sContext).showSnackBar(
                            SnackBar(
                              content: Text(
                                "Server error: ${err.response?.statusCode ?? 'Unknown'}",
                              ),
                            ),
                          );
                        }
                      } catch (err, st) {
                        logger.e(
                          "Unexpected error during submission",
                          error: err,
                          stackTrace: st,
                        );
                        if (sContext.mounted) {
                          ScaffoldMessenger.of(sContext).showSnackBar(
                            SnackBar(content: Text("Error: $err")),
                          );
                        }
                      }
                    },
                    child: const Text("Submit"),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
