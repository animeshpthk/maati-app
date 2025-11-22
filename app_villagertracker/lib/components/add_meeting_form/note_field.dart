import 'package:flutter/material.dart';

class NoteField extends StatelessWidget {
  final Function(String?) onSaved;
  final int? maxLength;
  const NoteField({required this.onSaved, this.maxLength, super.key});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      maxLength: maxLength ?? 100,
      decoration: InputDecoration(
        hintText: "Enter note",
        border: OutlineInputBorder(),
      ),
      validator: (value) {
        return null;
      },
      onSaved: (value) => onSaved(value!),
    );
  }
}
