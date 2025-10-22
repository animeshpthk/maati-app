import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class DocumentPreviewer extends StatefulWidget {
  final VoidCallback onPressed;
  final PlatformFile doc;
  const DocumentPreviewer({
    required this.onPressed,
    required this.doc,
    super.key,
  });

  @override
  State<DocumentPreviewer> createState() => _DocumentPreviewerState();
}

class _DocumentPreviewerState extends State<DocumentPreviewer> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: widget.onPressed,
        child: Container(
          width: 120,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade400),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.description, size: 40),
              const SizedBox(height: 8),
              Text(
                widget.doc.name,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
