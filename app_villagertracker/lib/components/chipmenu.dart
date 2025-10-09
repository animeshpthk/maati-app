import 'package:flutter/material.dart';

class ChipMenu extends StatefulWidget {
  const ChipMenu({
    required this.menuItemList,
    required this.initialSelectionIndex,
    this.selected = true,
    this.onSelected,
    super.key,
  });

  final List<(String, Widget?)> menuItemList;
  final int initialSelectionIndex;
  final Function(String)? onSelected;
  final bool selected;
  @override
  State<ChipMenu> createState() => _ChipMenuState();
}

class _ChipMenuState extends State<ChipMenu> {
  late String _selectedText;

  @override
  void initState() {
    super.initState();
    _selectedText = widget.menuItemList[widget.initialSelectionIndex].$1;
  }

  @override
  Widget build(BuildContext context) {
    return MenuAnchor(
      style: MenuStyle(alignment: AlignmentGeometry.bottomLeft),
      builder: (context, controller, child) {
        return FilterChip(
          //padding: EdgeInsets.symmetric(horizontal: 20),
          label: SizedBox(
            width: double.infinity,
            child: Text(_selectedText, textAlign: TextAlign.center),
          ),
          selected: widget.selected,
          showCheckmark: false,
          deleteIcon: Icon(Icons.arrow_drop_down),
          onDeleted: () {
            if (controller.isOpen) {
              controller.close();
            } else {
              controller.open();
            }
          },
          onSelected: (_) {
            if (controller.isOpen) {
              controller.close();
            } else {
              controller.open();
            }
          },
        );
      },
      menuChildren: [
        for (final rec in widget.menuItemList)
          MenuItemButton(
            leadingIcon: rec.$2,
            child: Text(rec.$1),
            onPressed: () {
              setState(() {
                _selectedText = rec.$1;
              });
              widget.onSelected?.call(rec.$1);
            },
          ),
      ],
    );
  }
}
