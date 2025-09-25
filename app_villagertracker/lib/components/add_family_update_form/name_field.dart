import 'package:flutter/material.dart';

class NameField extends StatelessWidget {
  final Function(String) onSaved;
  const NameField({required this.onSaved, super.key});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      decoration: InputDecoration(
        hintText: "Enter Name",
        border: OutlineInputBorder(),
      ),
      validator: (value) {
        if (value!.trim().isEmpty) {
          return 'Required';
        }
        return null;
      },
      onSaved: (value) {
        onSaved(value!);
      },
    );
  }
}
