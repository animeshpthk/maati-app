import 'package:flutter/material.dart';

class NoteField extends StatelessWidget {
  final Function(String?) onSaved;
  final int? maxLength;
  final String? initialValue;
  final bool required;
  const NoteField({
    required this.onSaved,
    this.maxLength,
    this.required = false,
    this.initialValue,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: initialValue,
      maxLength: maxLength ?? 100,
      decoration: InputDecoration(
        hintText: "Enter note",
        border: OutlineInputBorder(),
      ),
      validator: (value) {
        if (required && (value == null || value == "")) return "Required";
        return null;
      },
      onSaved: (value) => onSaved(value!),
    );
  }
}
