import 'package:flutter/material.dart';

class NoteField extends StatelessWidget {
  final Function(String?) onSaved;
  final bool required;
  const NoteField({required this.onSaved, this.required = false, super.key});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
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
