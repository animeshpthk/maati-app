import 'package:app_villagertracker/components/chipmenu.dart';
import 'package:app_villagertracker/components/custom_list_tile_for_houses.dart';
import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:app_villagertracker/models/house.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_smart_debouncer/flutter_smart_debouncer.dart';
import 'package:go_router/go_router.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

class HouseScreen extends StatefulWidget {
  final String villageId;
  final String userId;
  const HouseScreen({required this.villageId, required this.userId, super.key});

  @override
  State<HouseScreen> createState() => _HouseScreenState();
}

class _HouseScreenState extends State<HouseScreen> {
  final searchDebouncer = Debouncer<void>(
    delay: const Duration(milliseconds: 300),
  );

  static const int _pageSize = 10;
  late final PagingController<int, House> _pagingController;
  String _searchText = "";
  int? _noOfHomes;
  AppLogger logger = AppLogger();

  @override
  void initState() {
    super.initState();

    _pagingController = PagingController<int, House>(
      getNextPageKey: (state) =>
          state.lastPageIsEmpty ? null : state.nextIntPageKey,
      fetchPage: (pageKey) => _fetchPageList(pageKey),
    );
  }

  Future<List<House>> _fetchPageList(int pageKey) async {
    try {
      final responseP = await SingletonApiClient.apiClient.getHousesByVillageId(
        widget.villageId,
        pageKey,
        _pageSize,
        0,
        _searchText,
        null,
        _noOfHomes,
      );

      // Normal response → return items
      final items =
          responseP.result?.items.whereType<House>().toList() ?? <House>[];
      return items;
    } on DioException catch (error) {
      // Treat 404 as "no more pages" → return empty list
      final status = error.response?.statusCode;
      logger.i("DioException fetching page $pageKey, status: $status");

      if (status == 404) {
        return <House>[];
      }

      // Avoid initial first-page error flash: return empty list for page 1 instead of throwing.
      if (pageKey == 1) {
        logger.w(
          "First page fetch failed (page 1). Returning empty list to avoid initial error flash. Error: ${error.error}",
        );
        return <House>[];
      }

      // Other errors on later pages should propagate (so UI shows error state).
      rethrow;
    } catch (error, st) {
      logger.e("Error fetching houses", error: error, stackTrace: st);
      // For first page, avoid the flash — return empty list; otherwise rethrow.
      if (pageKey == 1) {
        return <House>[];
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
    final localizations = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(localizations?.houses ?? "Houses")),
      body: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Search + Filter
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                spacing: 10,
                children: [
                  Expanded(
                    flex: 2,
                    child: SearchBar(
                      hintText: localizations?.searchHouses ?? "Search Houses",
                      leading: const Icon(Icons.search),
                      padding: const WidgetStatePropertyAll<EdgeInsets>(
                        EdgeInsets.symmetric(horizontal: 16.0),
                      ),
                      onChanged: (text) {
                        searchDebouncer(() {
                          setState(() {
                            _searchText = text.toLowerCase().trim();
                          });
                          _pagingController.refresh();
                        });
                      },
                    ),
                  ),

                  Expanded(
                    child: ChipMenu(
                      initialSelectionIndex: 0,
                      onSelected: (value) {
                        final int? noH =
                            value ==
                                (localizations?.noOfHouses ?? "No. of Homes")
                            ? null
                            : int.parse(value);
                        _noOfHomes = noH;
                        _pagingController.refresh();
                      },
                      menuItemList: [
                        (localizations?.noOfHouses ?? 'No. of Homes', null),
                        ('1', null),
                        ('2', null),
                        ('3', null),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Add button
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: ElevatedButton.icon(
                onPressed: () async {
                  await context.push(
                    '/add_house/${widget.villageId}/${widget.userId}',
                  );
                  _pagingController.refresh();
                },
                icon: const Icon(Icons.add),
                label: Text(
                  "${localizations?.add ?? 'Add'} ${localizations?.houses ?? 'House'}",
                ),
              ),
            ),

            Expanded(
              child: PagingListener(
                controller: _pagingController,
                builder: (context, state, fetchNextPage) {
                  return PagedListView<int, House>.separated(
                    state: state,
                    fetchNextPage: fetchNextPage,
                    builderDelegate: PagedChildBuilderDelegate<House>(
                      newPageProgressIndicatorBuilder: (_) =>
                          const Center(child: CircularProgressIndicator()),
                      noItemsFoundIndicatorBuilder: (_) =>
                          const Center(child: Text("No Houses found.")),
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
                      itemBuilder: (context, house, index) {
                        return CustomListTileForHouses(
                          house: house,
                          onTap: () {
                            context.push(
                              '/houses/${widget.villageId}/${widget.userId}/${house.plotId}',
                              extra: house,
                            );
                          },
                          onEdit: () {
                            context
                                .push(
                                  '/edit_house/${widget.villageId}/${widget.userId}',
                                  extra: house,
                                )
                                .then((_) => _pagingController.refresh());
                          },
                          onDelete: () {
                            showDialog(
                              context: context,
                              builder: (BuildContext context) {
                                return AlertDialog(
                                  title: const Text("Delete House"),
                                  content: Text(
                                    "Are you sure you want to delete this house?\nMukhiya: ${house.mukhiyaName}",
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () async {
                                        Navigator.of(context).pop();

                                        await SingletonApiClient.apiClient
                                            .deleteHouse(house.plotId)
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
                                                    duration: const Duration(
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
                                            });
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
                    ),
                    separatorBuilder: (BuildContext context, int index) =>
                        const SizedBox(height: 10),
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
