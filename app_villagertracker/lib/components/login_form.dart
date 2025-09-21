import 'package:flutter/material.dart';

enum Rank { forestGuard, rangeGuard, rangeAssistant, rangeOverseer }

extension RankExtension on Rank {
  String get displayName {
    switch (this) {
      case Rank.forestGuard:
        return 'Forest Guard';
      case Rank.rangeGuard:
        return 'Range Guard';
      case Rank.rangeAssistant:
        return 'Range Assistant';
      case Rank.rangeOverseer:
        return 'Range Overseer';
    }
  }
}

class FormWidget extends StatefulWidget {
  const FormWidget({super.key});

  @override
  State<FormWidget> createState() => _FormWidgetState();
}

class _FormWidgetState extends State<FormWidget> {
  // A key for managing the form
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Variable to store the entered name
  // String _name = '';

  // // Variable to store the entered email
  // String _email = '';

  @override
  Widget build(BuildContext context) {
    final List<DropdownMenuEntry<Rank>> dropdownMenuEntries =
        <DropdownMenuEntry<Rank>>[];

    for (final Rank rank in Rank.values) {
      dropdownMenuEntries.add(
        DropdownMenuEntry<Rank>(value: rank, label: rank.displayName),
      );
    }
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          DropdownMenuFormField(
            dropdownMenuEntries: dropdownMenuEntries,
            label: Text("Select Role"),
            expandedInsets: EdgeInsets.zero,
          ),
          TextFormField(
            decoration: InputDecoration(
              hintText: "Enter your mobile number",
              border: OutlineInputBorder(),
            ),
          ),
          TextFormField(
            decoration: InputDecoration(
              hintText: "Enter your Officer ID",
              border: OutlineInputBorder(),
            ),
          ),
          SizedBox(height: 20),
          TextFormField(
            decoration: InputDecoration(
              hintText: "Enter your password",
              border: OutlineInputBorder(),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pushNamedAndRemoveUntil(
                '/home',
                (Route<dynamic> route) => false,
              );
            },
            child: Text("Login"),
          ),
        ],
      ),
    );
  }
}
