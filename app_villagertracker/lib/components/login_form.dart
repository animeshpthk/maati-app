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
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final List<DropdownMenuEntry<Rank>> dropdownMenuEntries = [
      for (final rank in Rank.values)
        DropdownMenuEntry<Rank>(value: rank, label: rank.displayName),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : MediaQuery.of(context).size.height;

        final smallGap = height * 0.015;
        final mediumGap = height * 0.025;
        final largeGap = height * 0.05;

        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: height),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownMenuFormField(
                dropdownMenuEntries: dropdownMenuEntries,
                label: const Text("Select Role"),
                expandedInsets: EdgeInsets.zero,
              ),
              SizedBox(height: mediumGap),

              TextFormField(
                decoration: const InputDecoration(
                  hintText: "Enter your mobile number",
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: smallGap),

              TextFormField(
                decoration: const InputDecoration(
                  hintText: "Enter your Officer ID",
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: smallGap),

              TextFormField(
                decoration: const InputDecoration(
                  hintText: "Enter your password",
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: largeGap),

              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    '/home',
                    (Route<dynamic> route) => false,
                  );
                },
                child: const Text("Login"),
              ),
            ],
          ),
        );
      },
    );
  }
}
