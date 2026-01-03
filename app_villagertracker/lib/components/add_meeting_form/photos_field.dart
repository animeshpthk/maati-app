import 'dart:io';
import 'dart:math';
import 'package:app_villagertracker/services/api.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class PhotosField extends StatefulWidget {
  final Function(List<String>) onChanged;
  final List<String>? initialValue;
  final bool allowGallery;

  const PhotosField({
    required this.onChanged,
    this.initialValue,
    this.allowGallery = false,
    super.key,
  });

  @override
  State<PhotosField> createState() => _PhotosFieldState();
}

class _PhotosFieldState extends State<PhotosField> {
  final ImagePicker picker = ImagePicker();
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = MediaQuery.of(context).size.width;
        final screenHeight = MediaQuery.of(context).size.height;

        final itemWidth = screenWidth * 0.3; // width of each photo/add button
        final itemHeight = itemWidth; // make it square
        final iconSize = itemWidth * 0.33;
        final textFontSize = itemWidth * 0.12;
        final spacing = screenWidth * 0.02;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              "Max Size: $MAXFILESIZE MB per image",
              style: TextStyle(fontSize: screenWidth * 0.035),
            ),
            SizedBox(height: screenHeight * 0.01),
            SizedBox(
              height: itemHeight, // height of the ListView = height of buttons
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  // Add Photo Button
                  InkWell(
                    onTap: pickPhoto,
                    child: Container(
                      width: itemWidth,
                      height: itemHeight, // make square
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade400),
                        borderRadius: BorderRadius.circular(itemWidth * 0.07),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_a_photo,
                              size: iconSize,
                              color: Colors.blue,
                            ),
                            SizedBox(height: itemHeight * 0.05),
                            Text(
                              "Add Photo",
                              style: TextStyle(fontSize: textFontSize),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  SizedBox(width: spacing),

                  if (!_isLoading)
                    ...List.generate(pickedPhotos.length, (index) {
                      final photo = pickedPhotos[index];
                      return Padding(
                        padding: EdgeInsets.only(right: spacing),
                        child: InkWell(
                          onTap: () => deletePhoto(index),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(
                              itemWidth * 0.07,
                            ),
                            child: FutureBuilder<Uint8List>(
                              future: photo.readAsBytes(),
                              builder: (context, snapshot) {
                                if (!snapshot.hasData) {
                                  return Center(
                                    child: CircularProgressIndicator(),
                                  );
                                }
                                return Image.memory(
                                  snapshot.data!,
                                  width: itemWidth,
                                  height: itemHeight,
                                  fit: BoxFit.cover,
                                );
                              },
                            ),
                          ),
                        ),
                      );
                    })
                  else
                    Center(child: CircularProgressIndicator()),
                ],
              ),
            ),
          ],
        );
      },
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
      ImageSource? imgsrc;
      await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (context) {
          return Padding(
            padding: EdgeInsets.only(
              bottom:
                  MediaQuery.of(context).viewInsets.bottom +
                  MediaQuery.of(context).size.height * 0.03,
              top: MediaQuery.of(context).size.height * 0.03,
              left: MediaQuery.of(context).size.width * 0.03,
              right: MediaQuery.of(context).size.width * 0.03,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.9,
                minWidth: MediaQuery.of(context).size.width * 0.9,
                maxHeight: MediaQuery.of(context).size.height * 0.15,
                minHeight: MediaQuery.of(context).size.height * 0.15,
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final iconSize = constraints.maxHeight * 0.5;
                  final fontSize = constraints.maxHeight * 0.2;
                  final spacing = constraints.maxHeight * 0.05;
                  final horizontalGap =
                      constraints.maxWidth * 0.02; // gap between buttons

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton.outlined(
                              onPressed: () {
                                setState(() {
                                  imgsrc = ImageSource.camera;
                                });
                                Navigator.of(context).pop();
                              },
                              icon: Icon(Icons.camera_alt, size: iconSize),
                            ),
                            SizedBox(height: spacing),
                            Text(
                              "From Camera",
                              style: TextStyle(fontSize: fontSize),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: horizontalGap),
                      if (widget.allowGallery) ...[
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              IconButton.outlined(
                                onPressed: () {
                                  setState(() {
                                    imgsrc = ImageSource.gallery;
                                  });
                                  Navigator.of(context).pop();
                                },
                                icon: Icon(Icons.photo, size: iconSize),
                              ),
                              SizedBox(height: spacing),
                              Text(
                                "From Gallery",
                                style: TextStyle(fontSize: fontSize),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ] else ...[
                        Expanded(child: SizedBox.shrink()),
                      ],
                    ],
                  );
                },
              ),
            ),
          );
        },
      );
      if (imgsrc != null) {
        final XFile? picked = await picker.pickImage(
          source: imgsrc!,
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
      }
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
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Photos Uploaded Successfully")));
      }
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
                  if (url != null && urlList.length > index) {
                    urlList.removeAt(index);
                  }
                  widget.onChanged(List<String>.from(urlList));
                });

                if (parentContext.mounted) {
                  ScaffoldMessenger.of(parentContext).showSnackBar(
                    const SnackBar(content: Text("Photo deleted successfully")),
                  );
                }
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
