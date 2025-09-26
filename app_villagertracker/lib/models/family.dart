import 'package:json_annotation/json_annotation.dart';
part 'family.g.dart';

@JsonSerializable()
class FamilySmall {
  String familyId;
  String mukhiyaName;
  String mukhiyaPhoto;
  @JsonKey(fromJson: _toString, toJson: _fromString)
  String relocationOption;

  FamilySmall({
    required this.familyId,
    required this.mukhiyaName,
    required this.mukhiyaPhoto,
    required this.relocationOption,
  });

  factory FamilySmall.fromJson(Map<String, dynamic> json) =>
      _$FamilySmallFromJson(json);

  Map<String, dynamic> toJson() => _$FamilySmallToJson(this);
  // Converter
  static String _toString(dynamic value) => value?.toString() ?? '';
  static dynamic _fromString(String value) => value;
}

@JsonSerializable()
class Family {
  final String familyId;
  final String villageId;
  final double lat;
  final double long;
  final String mukhiyaName;
  final String mukhiyaPhoto;
  final String mukhiyaAge;
  final String mukhiyaHealth;
  @JsonKey(fromJson: _toString, toJson: _fromString)
  final String relocationOption;

  final int currentOptionStage;
  final int currentOptionSubStage;

  final List<Member> members;
  final List<String> plots;

  final List<String> docs;
  final List<String> photos;
  final List<Map<String, dynamic>> updates;

  Family({
    required this.familyId,
    required this.villageId,
    required this.lat,
    required this.long,
    required this.mukhiyaName,
    required this.mukhiyaPhoto,
    required this.mukhiyaAge,
    required this.mukhiyaHealth,
    required this.relocationOption,
    required this.currentOptionStage,
    required this.currentOptionSubStage,
    required this.members,
    required this.plots,
    required this.docs,
    required this.photos,
    required this.updates,
  });

  factory Family.fromJson(Map<String, dynamic> json) => _$FamilyFromJson(json);

  Map<String, dynamic> toJson() => _$FamilyToJson(this);
  // Converter
  static String _toString(dynamic value) => value?.toString() ?? '';
  static dynamic _fromString(String value) => value;
}

@JsonSerializable()
class Member {
  final String name;
  final String age;
  final String gender;
  final String healthStatus;
  final String photo;
  final int currentOptionStage;
  final int currentOptionSubStage;
  final String relocationOption;
  final List<Map<String, dynamic>> updates;

  Member({
    required this.name,
    required this.age,
    required this.gender,
    required this.healthStatus,
    required this.photo,
    required this.currentOptionStage,
    required this.currentOptionSubStage,
    required this.relocationOption,
    required this.updates,
  });

  factory Member.fromJson(Map<String, dynamic> json) => _$MemberFromJson(json);

  Map<String, dynamic> toJson() => _$MemberToJson(this);
}
