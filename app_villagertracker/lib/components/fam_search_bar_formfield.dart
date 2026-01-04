import 'package:flutter/material.dart';
import 'package:flutter_smart_debouncer/flutter_smart_debouncer.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:app_villagertracker/models/family.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:dio/dio.dart';

class FamilySearchDropdownField extends StatefulWidget {
  final String villageId;
  final Function(FamilySmall?) onSelected;
  final String? label;

  /// Initial mukhiyaName string to pre-select
  final String? initialValue;

  const FamilySearchDropdownField({
    super.key,
    required this.villageId,
    required this.onSelected,
    this.label,
    this.initialValue,
  });

  @override
  State<FamilySearchDropdownField> createState() =>
      _FamilySearchDropdownFieldState();
}

class _FamilySearchDropdownFieldState extends State<FamilySearchDropdownField> {
  final Debouncer<void> searchDebouncer = Debouncer(
    delay: const Duration(milliseconds: 300),
  );

  static const int _pageSize = 10;
  late PagingController<int, FamilySmall> _pagingController;

  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;

  String _searchText = "";
  FamilySmall? _selectedFamily;

  @override
  void initState() {
    super.initState();

    _pagingController = PagingController<int, FamilySmall>(
      getNextPageKey: (state) =>
          state.lastPageIsEmpty ? null : state.nextIntPageKey,
      fetchPage: _fetchPage,
    );

    // --- Handle initialValue (mukhiyaName search) ---
    if (widget.initialValue != null && widget.initialValue!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final family = await _findFamilyByMukhiya(widget.initialValue!);

        if (!mounted) return;

        setState(() {
          if (family != null) {
            _selectedFamily = family;
            widget.onSelected(family);
          } else {
            _selectedFamily = null; // will show "Unknown"
          }
        });
      });
    }
  }

  @override
  void dispose() {
    _pagingController.dispose();
    _overlayEntry?.remove();
    super.dispose();
  }

  // --- API search for pagination ---
  Future<List<FamilySmall>> _fetchPage(int pageKey) async {
    try {
      final response = await SingletonApiClient.apiClient
          .getBeneficiariesByVillageId(
            widget.villageId,
            null,
            _searchText.isEmpty ? null : _searchText,
            pageKey,
            _pageSize,
            false,
          );

      return response.result?.whereType<FamilySmall>().toList() ?? [];
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return [];
      }

      if (pageKey == 1) return [];

      rethrow;
    }
  }

  // --- InitialValue search logic ---
  Future<FamilySmall?> _findFamilyByMukhiya(String mukhiyaName) async {
    final response = await SingletonApiClient.apiClient
        .getBeneficiariesByVillageId(
          widget.villageId,
          null,
          mukhiyaName, // search term
          1,
          20, // more results increases match chance
          false,
        );

    final list = response.result?.whereType<FamilySmall>().toList() ?? [];

    try {
      return list.firstWhere(
        (f) => f.mukhiyaName.toLowerCase() == mukhiyaName.toLowerCase(),
      );
    } catch (_) {
      return null;
    }
  }

  void _openOverlay() {
    _overlayEntry = _createOverlay();
    Overlay.of(context).insert(_overlayEntry!);
  }

  void _closeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  OverlayEntry _createOverlay() {
    final renderBox = context.findRenderObject() as RenderBox;
    final fieldSize = renderBox.size;

    return OverlayEntry(
      builder: (context) {
        return Positioned(
          width: fieldSize.width,
          child: CompositedTransformFollower(
            link: _layerLink,
            showWhenUnlinked: false,
            offset: Offset(0, fieldSize.height + 5),
            child: Material(
              elevation: 4,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                height: 350,
                padding: const EdgeInsets.all(8),
                child: Column(
                  children: [
                    TextField(
                      decoration: const InputDecoration(
                        hintText: "Search families...",
                        prefixIcon: Icon(Icons.search),
                      ),
                      onChanged: (value) {
                        searchDebouncer(() {
                          _searchText = value;
                          _pagingController.refresh();
                        });
                      },
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: PagingListener(
                        controller: _pagingController,
                        builder: (context, state, fetchNextPage) {
                          return PagedListView.separated(
                            state: state,
                            fetchNextPage: fetchNextPage,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 4),
                            builderDelegate:
                                PagedChildBuilderDelegate<FamilySmall>(
                                  noItemsFoundIndicatorBuilder: (_) =>
                                      const Center(
                                        child: Text("No families found"),
                                      ),
                                  newPageProgressIndicatorBuilder: (_) =>
                                      const Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                  itemBuilder: (context, item, index) {
                                    return ListTile(
                                      title: Text(item.mukhiyaName),
                                      subtitle: Text("ID: ${item.familyId}"),
                                      onTap: () {
                                        setState(() => _selectedFamily = item);
                                        widget.onSelected(item);
                                        _closeOverlay();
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
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: GestureDetector(
        onTap: () {
          if (_overlayEntry == null) {
            _openOverlay();
          } else {
            _closeOverlay();
          }
        },
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: widget.label ?? "Select family",
            border: const OutlineInputBorder(),
            suffixIcon: const Icon(Icons.arrow_drop_down),
          ),
          child: Text(
            _selectedFamily?.mukhiyaName ??
                (widget.initialValue != null ? "Unknown" : "Tap to select"),
            style: TextStyle(
              color: _selectedFamily == null ? Colors.grey : Colors.black,
            ),
          ),
        ),
      ),
    );
  }
}
