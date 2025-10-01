import 'dart:io';

import 'package:app_villagertracker/services/logger.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class PhotosField extends StatefulWidget {
  final ImagePicker picker;
  final Function(List<File>) onChanged;
  const PhotosField({required this.picker, required this.onChanged, super.key});

  @override
  State<PhotosField> createState() => _PhotosFieldState();
}

class _PhotosFieldState extends State<PhotosField> {
  AppLogger logger = AppLogger();
  List<File> galleryFiles = [];
  Future<void> _showPicker() async {
    final pickedFile = await widget.picker.pickImage(
      source: ImageSource.camera,
    );
    if (pickedFile != null) {
      setState(() => galleryFiles.add(File(pickedFile.path)));
      widget.onChanged(galleryFiles);
    }
  }

  void _dialogBoxShow(int index) {
    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text("Delete Image"),
        content: const Text("Are you sure you want to delete this image?"),
        actions: [
          TextButton(
            onPressed: () {
              setState(() => galleryFiles.removeAt(index));
              widget.onChanged(galleryFiles);
              Navigator.of(context).pop();
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("Cancel"),
          ),
        ],
        icon: const Icon(Icons.warning),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IconButton.filled(
          icon: Icon(Icons.add_a_photo),
          style: IconButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadiusGeometry.all(Radius.circular(10)),
            ),
          ),
          onPressed: () {
            _showPicker();
          },
        ),
        if (galleryFiles.isNotEmpty) Divider(),
        if (galleryFiles.isNotEmpty)
          SizedBox(
            height: 200,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemExtent: 112.5,
              itemCount: galleryFiles.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: EdgeInsets.only(right: 5),
                  child: InkWell(
                    onTap: () {
                      _dialogBoxShow(index);
                    },
                    child: ClipRRect(child: Image.file(galleryFiles[index])),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
