import 'package:flutter/material.dart';

class AttendeesField extends StatefulWidget {
  final List<TextEditingController> controllers;
  final Function(List<String>) onChanged;
  const AttendeesField({
    required this.controllers,
    required this.onChanged,
    super.key,
  });

  @override
  State<AttendeesField> createState() => _AttendeesFieldState();
}

class _AttendeesFieldState extends State<AttendeesField> {
  // Add a new field
  void _addField() {
    setState(() {
      widget.controllers.add(TextEditingController());
    });
  }

  // Remove a field
  void _removeField(int index) {
    setState(() {
      widget.controllers[index].dispose();
      widget.controllers.removeAt(index);
    });
  }

  @override
  void initState() {
    super.initState();
    if (widget.controllers.isEmpty) {
      widget.controllers.add(TextEditingController());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          fit: FlexFit.loose,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: widget.controllers.length,
            itemBuilder: (context, index) {
              return Row(
                children: [
                  Flexible(
                    child: TextFormField(
                      controller: widget.controllers[index],
                      decoration: InputDecoration(
                        labelText: "Attendee ${index + 1}",
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "Required";
                        }
                        return null;
                      },
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.remove_circle, color: Colors.red),
                    onPressed: widget.controllers.length > 1
                        ? () => _removeField(index)
                        : null,
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: _addField,
          icon: const Icon(Icons.add),
          label: const Text("Add Field"),
        ),
      ],
    );
  }
}
