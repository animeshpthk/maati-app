import 'package:flutter/material.dart';

class NameField extends StatelessWidget {
  final Function(String) onSaved;
  final String? initialValue;
  const NameField({required this.onSaved, this.initialValue, super.key});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      maxLength: 30,
      initialValue: initialValue,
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
