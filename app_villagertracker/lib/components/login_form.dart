import 'package:flutter/material.dart';
import 'package:app_villagertracker/services/logger.dart';

enum Rank { forestGuard, rangeAssistant, rangeOfficer, assistantDirector }

extension RankExtension on Rank {
  String get displayName {
    switch (this) {
      case Rank.forestGuard:
        return 'Forest Guard';
      case Rank.rangeAssistant:
        return 'Range Assistant';
      case Rank.rangeOfficer:
        return 'Range Officer';
      case Rank.assistantDirector:
        return 'Assistant Director';
    }
  }

  String get outputName {
    switch (this) {
      case Rank.forestGuard:
        return 'fg';
      case Rank.rangeAssistant:
        return 'ra';
      case Rank.rangeOfficer:
        return 'ro';
      case Rank.assistantDirector:
        return 'ad';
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
  bool _obscureText = true;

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
                keyboardType: TextInputType.phone,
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
                decoration: InputDecoration(
                  hintText: "Enter your password",
                  border: OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureText ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscureText = !_obscureText;
                      });
                      AppLogger logger = AppLogger();
                      logger.i(_obscureText);
                    },
                  ),
                ),
                obscureText: _obscureText,
                keyboardType: TextInputType.visiblePassword,
              ),
              SizedBox(height: largeGap),

              Hero(
                tag: "loginButton",
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pushNamedAndRemoveUntil(
                      '/home',
                      (Route<dynamic> route) => false,
                    );
                  },
                  child: const Text("Login"),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
