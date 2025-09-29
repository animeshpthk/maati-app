// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'family_update.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FamilyUpdatePayload _$FamilyUpdatePayloadFromJson(Map<String, dynamic> json) =>
    FamilyUpdatePayload(
      userId: json['userId'] as String,
      currentStage: json['currentStage'] as String,
      name: json['name'] as String,
      docs: (json['docs'] as List<dynamic>).map((e) => e as String).toList(),
      notes: json['notes'] as String?,
    );

Map<String, dynamic> _$FamilyUpdatePayloadToJson(
  FamilyUpdatePayload instance,
) => <String, dynamic>{
  'userId': instance.userId,
  'currentStage': instance.currentStage,
  'name': instance.name,
  'docs': instance.docs,
  'notes': ?instance.notes,
};

FamilyUpdate _$FamilyUpdateFromJson(Map<String, dynamic> json) => FamilyUpdate(
  updateId: json['updateId'] as String,
  currentStage: json['currentStage'] as String,
  name: json['name'] as String,
  docs: (json['docs'] as List<dynamic>).map((e) => e as String).toList(),
  notes: json['notes'] as String?,
  status: (json['status'] as num).toInt(),
  verifiedBy: json['verifiedBy'] as String,
  insertedBy: json['insertedBy'] as String,
  verifiedAt: DateTime.parse(json['verifiedAt'] as String),
  statusHistory: (json['statusHistory'] as List<dynamic>)
      .map((e) => e as Map<String, dynamic>)
      .toList(),
);

Map<String, dynamic> _$FamilyUpdateToJson(FamilyUpdate instance) =>
    <String, dynamic>{
      'updateId': instance.updateId,
      'currentStage': instance.currentStage,
      'name': instance.name,
      'docs': instance.docs,
      'notes': ?instance.notes,
      'status': instance.status,
      'verifiedBy': instance.verifiedBy,
      'insertedBy': instance.insertedBy,
      'verifiedAt': instance.verifiedAt.toIso8601String(),
      'statusHistory': instance.statusHistory,
    };

FamilyUpdateVerifyPayload _$FamilyUpdateVerifyPayloadFromJson(
  Map<String, dynamic> json,
) => FamilyUpdateVerifyPayload(
  type: json['type'] as String,
  userId: json['userId'] as String,
  updateId: json['updateId'] as String,
  comments: json['comments'] as String,
  familyId: json['familyId'] as String,
  status: (json['status'] as num).toInt(),
);

Map<String, dynamic> _$FamilyUpdateVerifyPayloadToJson(
  FamilyUpdateVerifyPayload instance,
) => <String, dynamic>{
  'type': instance.type,
  'userId': instance.userId,
  'updateId': instance.updateId,
  'comments': instance.comments,
  'familyId': instance.familyId,
  'status': instance.status,
};
