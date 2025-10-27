import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class DocumentPreviewer extends StatefulWidget {
  final VoidCallback onPressed;
  final PlatformFile doc;
  final double width;
  final double height;

  const DocumentPreviewer({
    required this.onPressed,
    required this.doc,
    required this.width,
    required this.height,
    super.key,
  });

  @override
  State<DocumentPreviewer> createState() => _DocumentPreviewerState();
}

class _DocumentPreviewerState extends State<DocumentPreviewer> {
  @override
  Widget build(BuildContext context) {
    final iconSize = widget.width * 0.33;
    final textFontSize = widget.width * 0.12;
    final padding = widget.width * 0.07;
    final spacing = widget.height * 0.05;

    return Padding(
      padding: EdgeInsets.only(right: widget.width * 0.02),
      child: InkWell(
        onTap: widget.onPressed,
        child: Container(
          width: widget.width,
          padding: EdgeInsets.all(padding),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade400),
            borderRadius: BorderRadius.circular(padding),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.description, size: iconSize),
              SizedBox(height: spacing),
              Text(
                widget.doc.name,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: textFontSize),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
