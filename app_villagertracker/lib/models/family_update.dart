import 'package:json_annotation/json_annotation.dart';
part 'family_update.g.dart';

@JsonSerializable(includeIfNull: false)
class FamilyUpdatePayload {
  String userId;
  String currentStage;
  String name;
  List<String> docs;
  String? notes;

  FamilyUpdatePayload({
    required this.userId,
    required this.currentStage,
    required this.name,
    required this.docs,
    this.notes,
  });

  factory FamilyUpdatePayload.fromJson(Map<String, dynamic> json) =>
      _$FamilyUpdatePayloadFromJson(json);

  Map<String, dynamic> toJson() => _$FamilyUpdatePayloadToJson(this);
}

@JsonSerializable(includeIfNull: false)
class FamilyUpdate {
  final String updateId;
  final String currentStage;
  final String name;
  final List<String> docs;
  final String? notes;
  final int status;
  final String verifiedBy;
  final String insertedBy;
  final DateTime verifiedAt;

  /// List of maps representing status history
  final List<Map<String, dynamic>> statusHistory;

  FamilyUpdate({
    required this.updateId,
    required this.currentStage,
    required this.name,
    required this.docs,
    this.notes,
    required this.status,
    required this.verifiedBy,
    required this.insertedBy,
    required this.verifiedAt,
    required this.statusHistory,
  });

  factory FamilyUpdate.fromJson(Map<String, dynamic> json) =>
      _$FamilyUpdateFromJson(json);

  Map<String, dynamic> toJson() => _$FamilyUpdateToJson(this);
}

@JsonSerializable(includeIfNull: false)
class FamilyUpdateVerifyPayload {
  final String type;
  final String userId;
  final String updateId;
  final String comments;
  final String familyId;
  final int status;
  FamilyUpdateVerifyPayload({
    required this.type,
    required this.userId,
    required this.updateId,
    required this.comments,
    required this.familyId,
    required this.status,
  });
  factory FamilyUpdateVerifyPayload.fromJson(Map<String, dynamic> json) =>
      _$FamilyUpdateVerifyPayloadFromJson(json);

  Map<String, dynamic> toJson() => _$FamilyUpdateVerifyPayloadToJson(this);
}
