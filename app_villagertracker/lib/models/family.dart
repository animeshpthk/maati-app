import 'package:json_annotation/json_annotation.dart';
part 'family.g.dart';

double _toDouble(dynamic value) {
  if (value == null) return 0.0;
  if (value is int) return value.toDouble();
  if (value is double) return value;
  return double.tryParse(value.toString()) ?? 0.0;
}

int _toInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  return int.tryParse(value.toString()) ?? 0;
}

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
  @JsonKey(fromJson: _toDouble)
  final double lat;
  @JsonKey(fromJson: _toDouble)
  final double long;
  final String mukhiyaName;
  final String mukhiyaPhoto;
  final String mukhiyaAge;
  final String mukhiyaHealth;
  @JsonKey(fromJson: _toString, toJson: _fromString)
  final String relocationOption;

  final String currentStage;
  @JsonKey(fromJson: _toInt)
  final int currentOptionStage;
  @JsonKey(fromJson: _toInt)
  final int currentOptionSubStage;

  final List<Member> members;
  final List<String> plots;

  final List<String> docs;
  final List<String> photos;

  final List<String> stagesCompleted;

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
    required this.currentStage,
    required this.currentOptionStage,
    required this.currentOptionSubStage,
    required this.members,
    required this.plots,
    required this.docs,
    required this.photos,
    required this.stagesCompleted,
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
  final String currentStage;
  @JsonKey(fromJson: _toInt)
  final int currentOptionStage;
  @JsonKey(fromJson: _toInt)
  final int currentOptionSubStage;
  final String relocationOption;
  final List<String> stagesCompleted;

  Member({
    required this.name,
    required this.age,
    required this.gender,
    required this.healthStatus,
    required this.photo,
    required this.currentStage,
    required this.currentOptionStage,
    required this.currentOptionSubStage,
    required this.relocationOption,
    required this.stagesCompleted,
  });

  factory Member.fromJson(Map<String, dynamic> json) => _$MemberFromJson(json);

  Map<String, dynamic> toJson() => _$MemberToJson(this);
}

@JsonSerializable(includeIfNull: false)
class UpdateDelete {
  final String type;
  final String? name;
  final String? age;
  final String? gender;
  final String userId;
  final String familyId;
  final String updateId;

  UpdateDelete({
    this.name,
    this.age,
    this.gender,
    required this.type,
    required this.userId,
    required this.familyId,
    required this.updateId,
  });

  factory UpdateDelete.fromJson(Map<String, dynamic> json) =>
      _$UpdateDeleteFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateDeleteToJson(this);
}

@JsonSerializable(includeIfNull: false)
class UpdateUpdate {
  final String? name;
  final List<String>? docs;
  final String userId;
  final String? notes;
  final String? nameUpdate;

  UpdateUpdate({
    this.name,
    required this.userId,
    this.docs,
    this.notes,
    this.nameUpdate,
  });

  factory UpdateUpdate.fromJson(Map<String, dynamic> json) =>
      _$UpdateUpdateFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateUpdateToJson(this);
}
