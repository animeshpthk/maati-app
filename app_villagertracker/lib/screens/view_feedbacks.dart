import 'package:app_villagertracker/components/custom_list_tile_for_feedback.dart';
import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:app_villagertracker/models/feedback.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_smart_debouncer/flutter_smart_debouncer.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

class ViewFeedbackScreen extends StatefulWidget {
  final String villageId;
  const ViewFeedbackScreen({required this.villageId, super.key});

  @override
  State<ViewFeedbackScreen> createState() => _ViewFeedbackScreenState();
}

class _ViewFeedbackScreenState extends State<ViewFeedbackScreen> {
  AppLogger logger = AppLogger();
  final searchDebouncer = Debouncer<void>(
    delay: const Duration(milliseconds: 300),
  );

  static const int _pageSize = 10;
  late final PagingController<int, FeedbackShort> _pagingController;
  String _searchText = "";

  @override
  void initState() {
    super.initState();
    _pagingController = PagingController<int, FeedbackShort>(
      getNextPageKey: (state) =>
          state.lastPageIsEmpty ? null : state.nextIntPageKey,
      fetchPage: (pageKey) => _fetchPageList(pageKey),
    );
  }

  Future<List<FeedbackShort>> _fetchPageList(int pageKey) async {
    try {
      final response = await SingletonApiClient.apiClient.getFeedbacks(
        widget.villageId,
        null,
        null,
        null,
        _searchText.isEmpty ? null : _searchText,
        pageKey,
        _pageSize,
      );

      // Normal response → return items
      final items =
          response.result?.items.whereType<FeedbackShort>().toList() ??
          <FeedbackShort>[];
      return items;
    } on DioException catch (error) {
      // Treat 404 as "no more pages" → return empty list
      final status = error.response?.statusCode;
      logger.i("DioException fetching page $pageKey, status: $status");

      if (status == 404) {
        return <FeedbackShort>[];
      }

      // Avoid initial first-page error flash: return empty list for page 1 instead of throwing.
      if (pageKey == 1) {
        logger.w(
          "First page fetch failed (page 1). Returning empty list to avoid initial error flash. Error: ${error.error}",
        );
        return <FeedbackShort>[];
      }

      // Other errors on later pages should propagate (so UI shows error state).
      rethrow;
    } catch (error, st) {
      logger.e("Error fetching feedbacks", error: error, stackTrace: st);
      // For first page, avoid the flash — return empty list; otherwise rethrow.
      if (pageKey == 1) {
        return <FeedbackShort>[];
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
    return Scaffold(
      appBar: AppBar(title: Text(loc?.viewFeedbacks ?? "View Feedbacks")),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
            child: SearchBar(
              hintText: loc?.searchFeedbacks ?? "Search Feedbacks",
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
          ),

          // Main content with pagination
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: PagingListener(
                controller: _pagingController,
                builder: (context, state, fetchNextPage) {
                  return PagedListView.separated(
                    state: state,
                    fetchNextPage: fetchNextPage,
                    separatorBuilder: (BuildContext context, int index) {
                      return const SizedBox(height: 10);
                    },
                    builderDelegate: PagedChildBuilderDelegate<FeedbackShort>(
                      newPageProgressIndicatorBuilder: (_) =>
                          const Center(child: CircularProgressIndicator()),
                      noItemsFoundIndicatorBuilder: (_) => Center(
                        child: Text(loc?.notAvailable ?? "No feedbacks found."),
                      ),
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
                      itemBuilder: (context, feedback, index) {
                        return FeedbackListTile(feedback: feedback);
                      },
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
