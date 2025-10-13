import 'package:flutter/material.dart';

class AttendeesField extends StatefulWidget {
  final Function(List<String>) onChanged;
  final List<String>? initialValue; // optional prepopulated attendees

  const AttendeesField({required this.onChanged, this.initialValue, super.key});

  @override
  State<AttendeesField> createState() => _AttendeesFieldState();
}

class _AttendeesFieldState extends State<AttendeesField> {
  final TextEditingController _controller = TextEditingController();
  late final List<String> _attendees;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _attendees = widget.initialValue != null
        ? List.from(widget.initialValue!)
        : [];
  }

  void _addAttendee(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      setState(() => _errorText = "Name cannot be empty");
      return;
    }

    if (_attendees.contains(trimmed)) {
      setState(() => _errorText = "Duplicate name");
      return;
    }

    setState(() {
      _attendees.add(trimmed);
      _controller.clear();
      _errorText = null;
    });

    widget.onChanged(_attendees);
  }

  void _removeAttendee(int index) {
    setState(() {
      _attendees.removeAt(index);
    });

    widget.onChanged(_attendees);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: List.generate(_attendees.length, (index) {
            return Chip(
              label: Text(_attendees[index]),
              onDeleted: () => _removeAttendee(index),
            );
          }),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                decoration: InputDecoration(
                  labelText: "Add attendee",
                  border: const OutlineInputBorder(),
                  errorText: _errorText,
                ),
                onSubmitted: _addAttendee,
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () => _addAttendee(_controller.text),
              child: const Text("Add"),
            ),
          ],
        ),
      ],
    );
  }
}
