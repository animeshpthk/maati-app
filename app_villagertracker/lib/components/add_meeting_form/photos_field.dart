import 'dart:io';
import 'dart:math';
import 'package:app_villagertracker/services/api.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class PhotosField extends StatefulWidget {
  final ImagePicker picker;
  final Function(List<String>) onChanged;
  final List<String>? initialValue;

  const PhotosField({
    required this.picker,
    required this.onChanged,
    this.initialValue,
    super.key,
  });

  @override
  State<PhotosField> createState() => _PhotosFieldState();
}

class _PhotosFieldState extends State<PhotosField> {
  static const int MAXFILESIZE = 1;
  final Dio dio = Dio();
  final AppLogger logger = AppLogger();

  bool _isLoading = false;
  List<XFile> pickedPhotos = [];
  List<String> urlList = [];
  Map<String, MultipartFile> output = {};

  @override
  void initState() {
    super.initState();
    urlList = widget.initialValue ?? [];
    if (urlList.isNotEmpty) {
      getInitialData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text("Max Size: ${MAXFILESIZE} MB per image"),
        const SizedBox(height: 8),
        SizedBox(
          height: 200,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              // Add Photo Button
              InkWell(
                onTap: pickPhoto,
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
                        Icon(Icons.add_a_photo, size: 40, color: Colors.blue),
                        SizedBox(height: 8),
                        Text("Add Photo"),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 8),

              if (!_isLoading)
                ...List.generate(pickedPhotos.length, (index) {
                  final photo = pickedPhotos[index];
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InkWell(
                      onTap: () => deletePhoto(index),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: FutureBuilder<Uint8List>(
                          future: photo.readAsBytes(),
                          builder: (context, snapshot) {
                            if (!snapshot.hasData)
                              return Center(child: CircularProgressIndicator());
                            return Image.memory(
                              snapshot.data!,
                              width: 120,
                              height: 200,
                              fit: BoxFit.cover,
                            );
                          },
                        ),
                      ),
                    ),
                  );
                })
              else
                const Center(child: CircularProgressIndicator()),
            ],
          ),
        ),
      ],
    );
  }

  bool fileLimitExceededCheck(List<XFile> files) {
    for (XFile file in files) {
      final fileSizeMB = File(file.path).lengthSync() / (1024 * 1024);
      if (fileSizeMB > MAXFILESIZE) return true;
    }
    return false;
  }

  Future<void> pickPhoto() async {
    try {
      final XFile? picked = await widget.picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 70,
        maxWidth: 1280,
        maxHeight: 1280,
      );

      if (picked == null) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('No image selected')));
        }
        return;
      }

      final List<XFile> newFiles = [picked];

      if (fileLimitExceededCheck(newFiles)) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                "One or more selected images exceed $MAXFILESIZE MB. Please select smaller files.",
              ),
            ),
          );
        }
        return;
      }

      setState(() => _isLoading = true);

      pickedPhotos = [...pickedPhotos, ...newFiles];
      await uploadPhotos(newFiles);

      widget.onChanged(urlList);
    } catch (e, st) {
      logger.e("pickPhoto error", error: e, stackTrace: st);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Unexpected Error: $e")));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> uploadPhotos(List<XFile> photos) async {
    try {
      Map<String, MultipartFile> temp = {};

      for (XFile photo in photos) {
        final bytes = await photo.readAsBytes();
        final file = MultipartFile.fromBytes(bytes, filename: photo.name);

        String fieldName = 'files[${photo.name}]';
        if (output.containsKey(fieldName) || temp.containsKey(fieldName)) {
          fieldName =
              'files[${Random.secure().nextInt(65535).toString()} ${photo.name}]';
        }
        temp[fieldName] = file;
      }

      output.addAll(temp);

      final response = await SingletonApiClient.apiClient.uploadFiles(temp);

      final newUrls = (response.result as Map<String, dynamic>).values
          .map((value) => value.toString())
          .toList();

      setState(() {
        urlList = [...urlList, ...newUrls];
      });

      logger.i("Uploaded Photos: $newUrls");
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Photos Uploaded Successfully")));
    } catch (error, st) {
      logger.e("uploadPhotos error", error: error, stackTrace: st);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Upload failed: ${error.toString()}")),
        );
      }
    }
  }

  Future<void> deletePhoto(int index) async {
    final photo = pickedPhotos[index];
    final url = urlList.length > index ? urlList[index] : null;

    final parentContext = context;

    showDialog(
      context: parentContext,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Delete Photo"),
        content: Text("Delete ${photo.name}?"),
        actions: [
          TextButton(
            onPressed: () async {
              setState(() {
                _isLoading = true;
              });
              Navigator.of(dialogContext).pop(); // Close dialog

              try {
                if (url != null) {
                  await SingletonApiClient.apiClient.deleteFile({'url': url});
                }

                if (!mounted) return;

                setState(() {
                  pickedPhotos.removeAt(index);
                  if (url != null && urlList.length > index)
                    urlList.removeAt(index);
                  widget.onChanged(List<String>.from(urlList));
                });

                if (parentContext.mounted)
                  ScaffoldMessenger.of(parentContext).showSnackBar(
                    const SnackBar(content: Text("Photo deleted successfully")),
                  );
                setState(() {
                  _isLoading = false;
                });
              } catch (error) {
                setState(() {
                  _isLoading = false;
                });
                if (parentContext.mounted) {
                  ScaffoldMessenger.of(parentContext).showSnackBar(
                    SnackBar(content: Text("Delete failed: $error")),
                  );
                }
              }
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text("Cancel"),
          ),
        ],
      ),
    );
  }

  void getInitialData() async {
    setState(() {
      _isLoading = true;
    });
    for (String url in urlList) {
      await SingletonApiClient.apiClient.getFile({'s3_uri': url}).then((
        response,
      ) async {
        String fileUrl = response.result!.url;
        final pic = await dio.get<List<int>>(
          fileUrl,
          options: Options(responseType: ResponseType.bytes),
        );
        if (pic.statusCode == 200 && pic.data != null) {
          XFile newpic = XFile.fromData(
            Uint8List.fromList(pic.data!),
            path: null,
            name: fileUrl.split('/').last,
            mimeType: 'image/jpeg',
          );
          List<XFile> newpickedPhotos = [...pickedPhotos];
          newpickedPhotos.add(newpic);
          setState(() {
            pickedPhotos = newpickedPhotos;
          });
        } else {
          throw Exception('Download Failed: ${pic.statusCode}');
        }
      });
    }
    setState(() {
      _isLoading = false;
    });
  }
}
