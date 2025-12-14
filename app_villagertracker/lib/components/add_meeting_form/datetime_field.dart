import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DateTimeField extends StatefulWidget {
  final DateTime? initialValue;
  final bool isRequired;
  final Function(DateTime?) onSaved;

  const DateTimeField({
    super.key,
    this.initialValue,
    this.isRequired = true,
    required this.onSaved,
  });

  @override
  State<DateTimeField> createState() => _DateTimeFieldState();
}

class _DateTimeFieldState extends State<DateTimeField> {
  DateTime? _selectedDateTime;

  @override
  void initState() {
    super.initState();
    _selectedDateTime = widget.initialValue;
  }

  Future<void> _pickDateTime(BuildContext context) async {
    if (!mounted) return;
    final now = DateTime.now();

    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime ?? now,
      firstDate: widget.initialValue ?? DateTime.fromMillisecondsSinceEpoch(0),
      lastDate: now,
    );

    if (!context.mounted || pickedDate == null) return;

    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime ?? now),
    );

    if (!mounted || pickedTime == null) return;

    final newDateTime = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );

    if (newDateTime.isBefore(now)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please select a future time")),
        );
      }
      return;
    }

    if (mounted) {
      setState(() => _selectedDateTime = newDateTime);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormField<DateTime>(
      initialValue: _selectedDateTime,
      validator: (value) {
        if (widget.isRequired && _selectedDateTime == null) {
          return "Date and time is required";
        }
        return null;
      },
      onSaved: (value) => widget.onSaved(_selectedDateTime),
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OutlinedButton(
            onPressed: () => _pickDateTime(context).then((_) {
              if (mounted) {
                field.didChange(_selectedDateTime);
              }
            }),
            style: OutlinedButton.styleFrom(
              side: BorderSide(
                color: field.hasError
                    ? Theme.of(context).colorScheme.error
                    : Theme.of(context).colorScheme.outline,
              ),
            ),
            child: Text(
              _selectedDateTime != null
                  ? DateFormat.yMd().add_jm().format(_selectedDateTime!)
                  : "Select date & time",
            ),
          ),
          if (field.hasError)
            Padding(
              padding: const EdgeInsets.only(top: 4, left: 15),
              child: Text(
                field.errorText!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: 12,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
