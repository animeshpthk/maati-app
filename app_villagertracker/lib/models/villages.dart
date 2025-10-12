import 'package:json_annotation/json_annotation.dart';
part 'villages.g.dart';

@JsonSerializable(includeIfNull: false)
class Village {
  final String name;
  final String villageId;

  Village({required this.name, required this.villageId});

  factory Village.fromJson(Map<String, dynamic> json) =>
      _$VillageFromJson(json);

  Map<String, dynamic> toJson() => _$VillageToJson(this);
}
