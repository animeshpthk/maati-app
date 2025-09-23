import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

class DocumentsField extends StatefulWidget {
  final Function(List<PlatformFile>) onChanged;
  const DocumentsField({required this.onChanged, super.key});

  @override
  State<DocumentsField> createState() => _DocumentsFieldState();
}

class _DocumentsFieldState extends State<DocumentsField> {
  List<PlatformFile> pickedDocs = [];
  Future<void> pickDocs() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'docx'],
      allowMultiple: true,
    );

    if (result != null) {
      setState(() {
        pickedDocs = [...pickedDocs, ...result.files];
      });
      widget.onChanged(pickedDocs);
    } else if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No documents selected')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        SizedBox(
          height: 140,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              // Add Doc Button
              InkWell(
                onTap: pickDocs,
                child: Container(
                  width: 120,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade400),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.upload_file,
                          size: 40,
                          color: Colors.blueAccent,
                        ),
                        SizedBox(height: 8),
                        Text("Add Doc"),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 8),

              // Existing Docs
              ...pickedDocs.map((doc) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: InkWell(
                    onTap: () {
                      // Confirm delete
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text("Delete Document"),
                          content: Text("Delete ${doc.name}?"),
                          actions: [
                            TextButton(
                              onPressed: () {
                                final newList = List<PlatformFile>.from(
                                  pickedDocs,
                                );
                                newList.remove(doc);
                                setState(() => pickedDocs = newList);
                                Navigator.of(context).pop();
                              },
                              child: const Text(
                                "Delete",
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(),
                              child: const Text("Cancel"),
                            ),
                          ],
                        ),
                      );
                    },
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
                            doc.name,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }
}
