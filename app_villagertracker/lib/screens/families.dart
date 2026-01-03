import 'package:app_villagertracker/components/chipmenu.dart';
import 'package:app_villagertracker/components/custom_list_tile_for_families.dart';
import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:app_villagertracker/models/family.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:collection/collection.dart';
import 'package:flutter_smart_debouncer/flutter_smart_debouncer.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

class FamilyScreen extends StatefulWidget {
  final String villageId;
  final String userId;
  const FamilyScreen({
    required this.villageId,
    required this.userId,
    super.key,
  });

  @override
  State<FamilyScreen> createState() => _FamilyScreenState();
}

class _FamilyScreenState extends State<FamilyScreen> {
  final searchDebouncer = Debouncer<void>(
    delay: const Duration(milliseconds: 300),
  );

  static const int _pageSize = 10;
  late final PagingController<int, FamilySmall> _pagingController;

  AppLogger logger = AppLogger();
  List<Set<String>> _optionsList = [
    {"Filter", ""},
  ];
  String _selectedValue = "";
  String _searchText = "";

  Future<void> getOptions(BuildContext context) async {
    try {
      final options = await SingletonApiClient.apiClient.getOptions();
      setState(() {
        _optionsList =
            [
              {AppLocalizations.of(context)?.filter ?? "Filter", ""},
            ] +
            (options.result?.items
                    .map((option) => {option.name, option.optionId})
                    .toList() ??
                []);
        _selectedValue = _optionsList[0].last;
      });
    } catch (error) {
      logger.e("Error fetching options", error: error);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to load filter options")),
        );
      }
    }
  }

  Future<List<FamilySmall>> _fetchPageList(int pageKey) async {
    try {
      final response = await SingletonApiClient.apiClient
          .getBeneficiariesByVillageId(
            widget.villageId,
            _selectedValue == "" ? null : _selectedValue,
            _searchText.isEmpty ? null : _searchText,
            pageKey,
            _pageSize,
            null,
          );

      // Normal response → return items
      final items =
          response.result?.whereType<FamilySmall>().toList() ?? <FamilySmall>[];
      return items;
    } on DioException catch (error) {
      // Treat 404 as "no more pages" → return empty list
      final status = error.response?.statusCode;
      logger.i("DioException fetching page $pageKey, status: $status");

      if (status == 404) {
        return <FamilySmall>[];
      }

      // Avoid initial first-page error flash: return empty list for page 1 instead of throwing.
      if (pageKey == 1) {
        logger.w(
          "First page fetch failed (page 1). Returning empty list to avoid initial error flash. Error: ${error.error}",
        );
        return <FamilySmall>[];
      }

      // Other errors on later pages should propagate (so UI shows error state).
      rethrow;
    } catch (error, st) {
      logger.e("Error fetching families", error: error, stackTrace: st);
      // For first page, avoid the flash — return empty list; otherwise rethrow.
      if (pageKey == 1) {
        return <FamilySmall>[];
      }
      rethrow;
    }
  }

  @override
  void initState() {
    super.initState();
    _pagingController = PagingController<int, FamilySmall>(
      getNextPageKey: (state) =>
          state.lastPageIsEmpty ? null : state.nextIntPageKey,
      fetchPage: (pageKey) => _fetchPageList(pageKey),
    );
    getOptions(context);
  }

  @override
  void dispose() {
    _pagingController.dispose();
    super.dispose();
  }

  void _refreshData() {
    _pagingController.refresh();
  }

  @override
  Widget build(BuildContext context) {
    AppLocalizations? loc = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(loc?.families ?? "Families")),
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
                  flex: 5,
                  child: SearchBar(
                    hintText: loc?.searchFamilies ?? "Search Families",
                    leading: Icon(Icons.search),
                    padding: const WidgetStatePropertyAll<EdgeInsets>(
                      EdgeInsets.symmetric(horizontal: 16.0),
                    ),
                    onChanged: (text) {
                      searchDebouncer(() {
                        setState(() {
                          _searchText = text.toLowerCase().trim();
                        });
                        _refreshData();
                      });
                    },
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Column(
                    children: [
                      ChipMenu(
                        selected:
                            _selectedValue !=
                            (AppLocalizations.of(context)?.filter ?? "Filter"),
                        menuItemList: _optionsList
                            .map((options) => (options.first, null))
                            .toList(),
                        initialSelectionIndex: 0,
                        onSelected: (value) {
                          setState(() {
                            _selectedValue =
                                _optionsList
                                    .firstWhereOrNull(
                                      (option) => option.first == value,
                                    )
                                    ?.last ??
                                "";
                          });
                          _refreshData();
                        },
                      ),
                    ],
                  ),
                ),
              ],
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
                  builderDelegate: PagedChildBuilderDelegate<FamilySmall>(
                    newPageProgressIndicatorBuilder: (_) =>
                        const Center(child: CircularProgressIndicator()),
                    noItemsFoundIndicatorBuilder: (_) =>
                        const Center(child: Text("No families found.")),
                    firstPageErrorIndicatorBuilder: (_) => Center(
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
                    itemBuilder: (context, family, index) {
                      return CustomListTileForFamilies(
                        userId: widget.userId,
                        villageId: widget.villageId,
                        family: family,
                        optionName:
                            _optionsList
                                .firstWhereOrNull(
                                  (option) =>
                                      option.last == family.relocationOption,
                                )
                                ?.first ??
                            "",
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
