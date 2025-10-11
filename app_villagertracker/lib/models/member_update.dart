import 'package:json_annotation/json_annotation.dart';
part 'member_update.g.dart';

@JsonSerializable()
class MemberUpdatePayload {
  final String userId;
  final String name;
  final String age;
  final List<String> docs;
  final String gender;
  final String nameUpdate;
  final String currentStage;
  final String? notes;

  MemberUpdatePayload({
    required this.userId,
    required this.name,
    required this.age,
    required this.docs,
    required this.gender,
    required this.nameUpdate,
    required this.currentStage,
    this.notes,
  });

  factory MemberUpdatePayload.fromJson(Map<String, dynamic> json) =>
      _$MemberUpdatePayloadFromJson(json);

  Map<String, dynamic> toJson() => _$MemberUpdatePayloadToJson(this);
}

@JsonSerializable()
class MemberUpdate {
  final String updateId;
  final String currentStage;
  final String? notes;
  final List<String> docs;
  final int status;
  final String name;
  final String verifiedBy;
  final String insertedBy;
  final DateTime verifiedAt;

  /// List of map objects for status history
  final List<Map<String, dynamic>> statusHistory;

  MemberUpdate({
    required this.updateId,
    required this.currentStage,
    this.notes,
    required this.status,
    required this.name,
    required this.docs,
    required this.verifiedBy,
    required this.insertedBy,
    required this.verifiedAt,
    required this.statusHistory,
  });

  factory MemberUpdate.fromJson(Map<String, dynamic> json) =>
      _$MemberUpdateFromJson(json);

  Map<String, dynamic> toJson() => _$MemberUpdateToJson(this);
}

@JsonSerializable(includeIfNull: false)
class MemberUpdateVerifyPayload {
  final String type;
  final String name;
  final String age;
  final String gender;
  final String userId;
  final String updateId;
  final String comments;
  final String familyId;
  final int status;
  MemberUpdateVerifyPayload({
    required this.type,
    required this.name,
    required this.age,
    required this.gender,
    required this.userId,
    required this.updateId,
    required this.comments,
    required this.familyId,
    required this.status,
  });
  factory MemberUpdateVerifyPayload.fromJson(Map<String, dynamic> json) =>
      _$MemberUpdateVerifyPayloadFromJson(json);

  Map<String, dynamic> toJson() => _$MemberUpdateVerifyPayloadToJson(this);
}
