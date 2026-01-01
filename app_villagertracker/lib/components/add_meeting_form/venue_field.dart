import 'package:flutter/material.dart';

class VenueField extends StatelessWidget {
  final Function(String) onSaved;
  const VenueField({required this.onSaved, super.key});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      maxLength: 50,
      decoration: InputDecoration(
        hintText: "Enter Venue",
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
