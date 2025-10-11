// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'member_update.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MemberUpdatePayload _$MemberUpdatePayloadFromJson(Map<String, dynamic> json) =>
    MemberUpdatePayload(
      userId: json['userId'] as String,
      name: json['name'] as String,
      age: json['age'] as String,
      docs: (json['docs'] as List<dynamic>).map((e) => e as String).toList(),
      gender: json['gender'] as String,
      nameUpdate: json['nameUpdate'] as String,
      currentStage: json['currentStage'] as String,
      notes: json['notes'] as String?,
    );

Map<String, dynamic> _$MemberUpdatePayloadToJson(
  MemberUpdatePayload instance,
) => <String, dynamic>{
  'userId': instance.userId,
  'name': instance.name,
  'age': instance.age,
  'docs': instance.docs,
  'gender': instance.gender,
  'nameUpdate': instance.nameUpdate,
  'currentStage': instance.currentStage,
  'notes': instance.notes,
};

MemberUpdate _$MemberUpdateFromJson(Map<String, dynamic> json) => MemberUpdate(
  updateId: json['updateId'] as String,
  currentStage: json['currentStage'] as String,
  notes: json['notes'] as String?,
  status: (json['status'] as num).toInt(),
  name: json['name'] as String,
  docs: (json['docs'] as List<dynamic>).map((e) => e as String).toList(),
  verifiedBy: json['verifiedBy'] as String,
  insertedBy: json['insertedBy'] as String,
  verifiedAt: DateTime.parse(json['verifiedAt'] as String),
  statusHistory: (json['statusHistory'] as List<dynamic>)
      .map((e) => e as Map<String, dynamic>)
      .toList(),
);

Map<String, dynamic> _$MemberUpdateToJson(MemberUpdate instance) =>
    <String, dynamic>{
      'updateId': instance.updateId,
      'currentStage': instance.currentStage,
      'notes': instance.notes,
      'docs': instance.docs,
      'status': instance.status,
      'name': instance.name,
      'verifiedBy': instance.verifiedBy,
      'insertedBy': instance.insertedBy,
      'verifiedAt': instance.verifiedAt.toIso8601String(),
      'statusHistory': instance.statusHistory,
    };

MemberUpdateVerifyPayload _$MemberUpdateVerifyPayloadFromJson(
  Map<String, dynamic> json,
) => MemberUpdateVerifyPayload(
  type: json['type'] as String,
  name: json['name'] as String,
  age: json['age'] as String,
  gender: json['gender'] as String,
  userId: json['userId'] as String,
  updateId: json['updateId'] as String,
  comments: json['comments'] as String,
  familyId: json['familyId'] as String,
  status: (json['status'] as num).toInt(),
);

Map<String, dynamic> _$MemberUpdateVerifyPayloadToJson(
  MemberUpdateVerifyPayload instance,
) => <String, dynamic>{
  'type': instance.type,
  'name': instance.name,
  'age': instance.age,
  'gender': instance.gender,
  'userId': instance.userId,
  'updateId': instance.updateId,
  'comments': instance.comments,
  'familyId': instance.familyId,
  'status': instance.status,
};
