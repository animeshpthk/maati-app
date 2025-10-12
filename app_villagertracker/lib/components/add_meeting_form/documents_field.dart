import 'dart:math';

import 'package:app_villagertracker/services/api.dart';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:rename/platform_file_editors/abs_platform_file_editor.dart';

class DocumentsField extends StatefulWidget {
  final Function(List<String>) onChanged;
  final List<String>? initialValue;
  const DocumentsField({required this.onChanged, this.initialValue, super.key});

  @override
  State<DocumentsField> createState() => _DocumentsFieldState();
}

class _DocumentsFieldState extends State<DocumentsField> {
  bool _isLoading = false;
  final Dio dio = Dio();
  static const int MAXFILESIZE = 1;
  List<PlatformFile> pickedDocs = [];
  List<String> urlList = [];
  Map<String, MultipartFile> output = {};

  @override
  void initState() {
    super.initState();
    urlList = widget.initialValue ?? [];
    if (urlList.isNotEmpty) getInitialData();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text("Max Size: $MAXFILESIZE MB per file"),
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
              if (!_isLoading) ...[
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
                                onPressed: () async {
                                  final newList = List<PlatformFile>.from(
                                    pickedDocs,
                                  );
                                  int urlIndex = newList.indexOf(doc);
                                  newList.remove(doc);
                                  String url = urlList.removeAt(urlIndex);
                                  await SingletonApiClient.apiClient
                                      .deleteFile({'url': url})
                                      .then((response) {
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(response.message),
                                            ),
                                          );
                                          widget.onChanged(urlList);
                                          setState(() => pickedDocs = newList);
                                          Navigator.of(context).pop();
                                        }
                                      })
                                      .catchError((error) {
                                        urlList.insert(urlIndex, url);
                                        if (error is DioException) {
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  error.error.toString(),
                                                ),
                                              ),
                                            );
                                          }
                                        } else {
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  "Unexpected Error: $error",
                                                ),
                                              ),
                                            );
                                          }
                                        }
                                      });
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
              ] else ...[
                Center(child: CircularProgressIndicator()),
              ],
            ],
          ),
        ),
      ],
    );
  }

  bool fileLimitExceededCheck(List<PlatformFile> files) {
    for (PlatformFile file in files) {
      if (file.size > MAXFILESIZE * 1024 * 1024) return true;
    }
    return false;
  }

  Future<void> pickDocs() async {
    setState(() {
      _isLoading = true;
    });
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'csv'],
      allowMultiple: true,
      withData: true,
    );

    if (result != null) {
      logger.i(result.files);
      bool fileLimitExceeded = fileLimitExceededCheck(result.files);
      if (!fileLimitExceeded) {
        setState(() {
          pickedDocs = [...pickedDocs, ...result.files];
        });
        await uploadDocs(result);

        logger.i(output);
        widget.onChanged(urlList);
        logger.i("onChanged shouldve run");
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                "One or more of the files you uploaded exceeds $MAXFILESIZE MB file size limit. Please try again.",
              ),
            ),
          );
        }
      }
      setState(() {
        _isLoading = false;
      });
    } else if (mounted) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No documents selected')));
    }
  }

  Future<void> uploadDocs(FilePickerResult result) async {
    List<MultipartFile> files = result.files
        .map(
          (PlatformFile file) => MultipartFile.fromBytes(
            file.bytes as List<int>,
            filename: file.name,
          ),
        )
        .toList();
    Map<String, MultipartFile> temp = {};
    for (final file in files) {
      final customName = file.filename?.split('/').last ?? "_backupName";
      String fieldName = 'files[$customName]';
      if (output.containsKey(fieldName) || temp.containsKey(fieldName)) {
        fieldName =
            'files[${Random.secure().nextInt(65535).toString()} $customName]';
      }
      temp[fieldName] = file;
    }
    output.addAll(temp);
    await SingletonApiClient.apiClient
        .uploadFiles(temp)
        .then((response) {
          logger.i(
            (response.result as Map<String, dynamic>).values
                .map((value) => value.toString())
                .toList(),
          );
          logger.i(urlList);
          setState(() {
            urlList = [
              ...urlList,
              ...(response.result as Map<String, dynamic>).values.map(
                (value) => value.toString(),
              ),
            ];
          });
          logger.i(urlList);
        })
        .catchError((error) {
          if (error is DioException) {
            logger.e(error.error, error: error);
            logger.e('❌ Upload failed: ${error.message}');
            logger.e('Response: ${error.response?.data}');
            logger.e('Status code: ${error.response?.statusCode}');
            logger.e('Request options: ${error.requestOptions.uri}');
            if (mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(error.error.toString())));
            }
          } else {
            logger.e(error: error, error.runtimeType);
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("Unexpected Error: ${error.toString()}"),
                ),
              );
            }
          }
          return error;
        });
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
          PlatformFile newpic = PlatformFile(
            bytes: Uint8List.fromList(pic.data!),
            size: Uint8List.fromList(pic.data!).length,
            path: null,
            name: fileUrl.split('/').last,
          );
          List<PlatformFile> newpickedPhotos = [...pickedDocs];
          newpickedPhotos.add(newpic);
          setState(() {
            pickedDocs = newpickedPhotos;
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
