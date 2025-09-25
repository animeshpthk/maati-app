import 'package:flutter/material.dart';

class NoteField extends StatelessWidget {
  final Function(String?) onSaved;
  const NoteField({required this.onSaved, super.key});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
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
