import 'package:app_villagertracker/components/add_feedback_form.dart';
import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class AddFeedbackScreen extends StatelessWidget {
  const AddFeedbackScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(loc?.giveFeedback ?? "Give Feedback")),
      body: Padding(
        padding: EdgeInsetsGeometry.all(40),
        child: const AddFeedbackForm(),
      ),
    );
  }
}
