import 'package:flutter/material.dart';

class NoteField extends StatelessWidget {
  final Function(String?) onSaved;
  final bool required;
  final String? initialValue;
  const NoteField({
    required this.onSaved,
    this.required = false,
    this.initialValue,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: initialValue,
      decoration: InputDecoration(
        hintText: "Enter note",
        border: OutlineInputBorder(),
      ),
      validator: (value) {
        if (required && (value == null || value.trim().isEmpty)) {
          return "Required";
        }
        return null;
      },
      onSaved: (value) => onSaved(value!),
    );
  }
}
