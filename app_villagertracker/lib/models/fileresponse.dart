import 'package:json_annotation/json_annotation.dart';

part 'fileresponse.g.dart';

@JsonSerializable(includeIfNull: false)
class FileResponse {
  final String url;

  FileResponse({required this.url});

  factory FileResponse.fromJson(Map<String, dynamic> json) =>
      _$FileResponseFromJson(json);

  Map<String, dynamic> toJson() => _$FileResponseToJson(this);
}
