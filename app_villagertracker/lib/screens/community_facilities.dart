import 'package:app_villagertracker/components/chipmenu.dart';
import 'package:app_villagertracker/components/custom_list_tile_for_plots.dart';
import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:app_villagertracker/main.dart';
import 'package:app_villagertracker/models/building.dart';
import 'package:app_villagertracker/models/user.dart';
import 'package:app_villagertracker/screens/edit_plot.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:app_villagertracker/services/secure_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_smart_debouncer/flutter_smart_debouncer.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:collection/collection.dart';

class CommunityFacilitiesScreen extends StatefulWidget {
  final String villageId;
  const CommunityFacilitiesScreen({required this.villageId, super.key});

  @override
  State<CommunityFacilitiesScreen> createState() =>
      _CommunityFacilitiesScreenState();
}

class _CommunityFacilitiesScreenState extends State<CommunityFacilitiesScreen> {
  final searchDebouncer = Debouncer<void>(
    delay: const Duration(milliseconds: 300),
  );

  static const int _pageSize = 10;
  late final PagingController<int, Plot> _pagingController;
  final AppLogger logger = AppLogger();

  User? user;
  String selectedTypeId = 'All';
  String _searchText = '';
  List<Building> responseBuildings = [];

  @override
  void initState() {
    super.initState();

    // New API: supply getNextPageKey and fetchPage (fetchPage returns Future<List<Plot>>)
    _pagingController = PagingController<int, Plot>(
      getNextPageKey: (state) =>
          state.lastPageIsEmpty ? null : state.nextIntPageKey,
      fetchPage: (pageKey) => _fetchPageList(pageKey),
    );

    _initUserAndBuildings();
  }

  Future<void> _initUserAndBuildings() async {
    user = await AuthStorage.instance.getUser();
    try {
      final responseB = await SingletonApiClient.apiClient
          .getBuildingsByVillageId(widget.villageId, user!.userId);
      responseBuildings =
          responseB.result?.items.whereType<Building>().toList() ?? [];
      if (mounted) setState(() {});
    } catch (e, st) {
      logger.e("Error loading buildings", error: e, stackTrace: st);
    }

    // trigger initial fetch after first frame to avoid build-race / flash
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _pagingController.refresh();
      }
    });
  }

  /// Fetch a single page of plots. Return a List of Plots.
  /// For 404 -> return empty list (end of pages).
  /// For first page failures -> return empty list (prevents initial error flash).
  /// For later page failures -> rethrow so Paged widgets show proper error.
  Future<List<Plot>> _fetchPageList(int pageKey) async {
    try {
      final responseP = await SingletonApiClient.apiClient.getPlotByVillageId(
        widget.villageId,
        "0",
        user!.userId,
        pageKey,
        _pageSize,
        _searchText,
        selectedTypeId == 'All' ? null : selectedTypeId,
      );

      // Normal response → return items
      final items =
          responseP.result?.items.whereType<Plot>().toList() ?? <Plot>[];
      return items;
    } on DioException catch (error) {
      // Treat 404 as "no more pages" → return empty list
      final status = error.response?.statusCode;
      logger.i("DioException fetching page $pageKey, status: $status");

      if (status == 404) {
        return <Plot>[];
      }

      // Avoid initial first-page error flash: return empty list for page 1 instead of throwing.
      if (pageKey == 1) {
        logger.w(
          "First page fetch failed (page 1). Returning empty list to avoid initial error flash. Error: ${error.error}",
        );
        return <Plot>[];
      }

      // Other errors on later pages should propagate (so UI shows error state).
      rethrow;
    } catch (error, st) {
      logger.e("Error fetching plots", error: error, stackTrace: st);
      // For first page, avoid the flash — return empty list; otherwise rethrow.
      if (pageKey == 1) {
        return <Plot>[];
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
      appBar: AppBar(
        title: Text(loc?.communityFacilities ?? "Community Facilities"),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Building type filter
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: [
                  Text(
                    "${loc?.type ?? "Type"}:",
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  ChipMenu(
                    initialSelectionIndex: 0,
                    onSelected: (value) {
                      selectedTypeId =
                          responseBuildings
                              .firstWhereOrNull((b) => b.name == value)
                              ?.typeId ??
                          "";
                      _onSearchOrFilterChanged();
                    },
                    menuItemList:
                        [('All', null)] +
                        responseBuildings
                            .map((b) => (b.name.toString(), null))
                            .toList(),
                  ),
                ],
              ),
            ),

            // Search bar + New button
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                spacing: 20,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SearchBar(
                    hintText: loc?.searchPlot ?? "Search Plots",
                    leading: const Icon(Icons.search),
                    padding: const WidgetStatePropertyAll<EdgeInsets>(
                      EdgeInsets.symmetric(horizontal: 16.0),
                    ),
                    onChanged: (text) {
                      searchDebouncer(() {
                        _searchText = text.toLowerCase().trim();
                        _onSearchOrFilterChanged();
                      });
                    },
                  ),
                  if (userStatus == 1)
                    ElevatedButton.icon(
                      onPressed: () async {
                        await context.push(
                          '/add_plot/${widget.villageId}/:userId',
                        );
                        _onSearchOrFilterChanged();
                      },
                      icon: const Icon(Icons.add),
                      label: Text(loc?.newPlot ?? "New Plot"),
                    ),
                ],
              ),
            ),

            // Paged List (infinite scroll)
            Expanded(
              child: PagingListener<int, Plot>(
                controller: _pagingController,
                builder: (context, state, fetchNextPage) {
                  return PagedListView<int, Plot>(
                    state: state,
                    fetchNextPage: fetchNextPage,
                    builderDelegate: PagedChildBuilderDelegate<Plot>(
                      firstPageProgressIndicatorBuilder: (context) =>
                          const Center(child: CircularProgressIndicator()),
                      itemBuilder: (context, plot, index) {
                        return CustomListTileForPlots(
                          plot: plot,
                          buildingName:
                              responseBuildings
                                  .firstWhereOrNull(
                                    (b) => b.typeId == plot.typeId,
                                  )
                                  ?.name ??
                              "",
                          onTap: () async {
                            await context.push(
                              '/community_facilities/plot_view/${widget.villageId}/${user!.userId}',
                              extra: plot,
                            );
                            _onSearchOrFilterChanged();
                          },
                          onEdit: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    EditPlotScreen(plot: plot),
                              ),
                            );
                            _onSearchOrFilterChanged();
                          },
                          onDelete: () {
                            showDialog(
                              context: context,
                              builder: (BuildContext context) {
                                return AlertDialog(
                                  title: const Text("Delete Plot"),
                                  content: Text(
                                    "Are you sure you want to delete this plot?\nPlot ID: ${plot.plotId}",
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () async {
                                        Navigator.of(context).pop();
                                        try {
                                          final delresponse =
                                              await SingletonApiClient.apiClient
                                                  .deletePlot(plot.plotId);
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                behavior:
                                                    SnackBarBehavior.floating,
                                                duration: const Duration(
                                                  seconds: 2,
                                                ),
                                                content: Text(
                                                  delresponse.message,
                                                ),
                                              ),
                                            );
                                          }
                                          _onSearchOrFilterChanged();
                                        } catch (error) {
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
                                            logger.e(
                                              error: error,
                                              "Unknown Error",
                                            );
                                            if (context.mounted) {
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                const SnackBar(
                                                  content: Text(
                                                    "An Unexpected Exception Occured",
                                                  ),
                                                ),
                                              );
                                            }
                                          }
                                        }
                                      },
                                      child: const Text("Delete"),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        Navigator.of(context).pop();
                                      },
                                      child: const Text("Cancel"),
                                    ),
                                  ],
                                  icon: const Icon(Icons.warning),
                                );
                              },
                            );
                          },
                        );
                      },
                      newPageProgressIndicatorBuilder: (_) =>
                          const Center(child: CircularProgressIndicator()),
                      noItemsFoundIndicatorBuilder: (_) =>
                          const Center(child: Text("No Plots found.")),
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
