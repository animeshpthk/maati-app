import 'dart:async';
import 'package:flutter/material.dart';
import 'package:rxdart/rxdart.dart';

class PaginatedSearchProvider<T> extends ChangeNotifier {
  final Future<List<T>> Function(String query, int page) fetchPage;
  final int pageSize;
  final Duration debounceDuration;

  PaginatedSearchProvider({
    required this.fetchPage,
    this.pageSize = 5,
    this.debounceDuration = const Duration(milliseconds: 500),
  }) {
    _init();
  }

  final _searchSubject = BehaviorSubject<String>();
  List<T> items = [];
  int _page = 1;
  bool isLoading = false;
  bool hasMore = true;
  String _currentQuery = '';

  void _init() {
    _searchSubject
        .debounceTime(debounceDuration)
        .listen((query) => _search(query));
  }

  void onQueryChanged(String query) {
    _searchSubject.add(query);
  }

  Future<void> _search(String query) async {
    _currentQuery = query;
    _page = 1;
    hasMore = true;
    items.clear();
    await _loadNextPage();
  }

  Future<void> loadNextPage() async {
    if (!isLoading && hasMore) {
      await _loadNextPage();
    }
  }

  Future<void> _loadNextPage() async {
    isLoading = true;
    notifyListeners();

    try {
      final newItems = await fetchPage(_currentQuery, _page);
      items.addAll(newItems);
      if (newItems.length < pageSize) {
        hasMore = false;
      } else {
        _page++;
      }
    } catch (_) {
      hasMore = false;
    }

    isLoading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _searchSubject.close();
    super.dispose();
  }
}
