import 'package:json_annotation/json_annotation.dart';
part 'family.g.dart';

@JsonSerializable()
class Family {
  String familyId;
  String mukhiyaName;
  String mukhiyaPhoto;
  String relocationOption;

  Family({
    required this.familyId,
    required this.mukhiyaName,
    required this.mukhiyaPhoto,
    required this.relocationOption,
  });

  factory Family.fromJson(Map<String, dynamic> json) => _$FamilyFromJson(json);

  Map<String, dynamic> toJson() => _$FamilyToJson(this);
}
