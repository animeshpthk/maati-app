// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'facilities.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Facility _$FacilityFromJson(Map<String, dynamic> json) => Facility(
  name: json['name'] as String,
  villageId: json['villageId'] as String,
  facilityId: json['facilityId'] as String,
  deleted: json['deleted'] as bool,
);

Map<String, dynamic> _$FacilityToJson(Facility instance) => <String, dynamic>{
  'name': instance.name,
  'villageId': instance.villageId,
  'facilityId': instance.facilityId,
  'deleted': instance.deleted,
};

FacilityVerificationPayload _$FacilityVerificationPayloadFromJson(
  Map<String, dynamic> json,
) => FacilityVerificationPayload(
  userId: json['userId'] as String,
  facilityId: json['facilityId'] as String,
  villageId: json['villageId'] as String,
  name: json['name'] as String,
  docs:
      (json['docs'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  notes: json['notes'] as String,
);

Map<String, dynamic> _$FacilityVerificationPayloadToJson(
  FacilityVerificationPayload instance,
) => <String, dynamic>{
  'userId': instance.userId,
  'facilityId': instance.facilityId,
  'villageId': instance.villageId,
  'name': instance.name,
  'docs': instance.docs,
  'notes': instance.notes,
};

FacilityVerificationUpdate _$FacilityVerificationUpdateFromJson(
  Map<String, dynamic> json,
) => FacilityVerificationUpdate(
  userId: json['userId'] as String,
  name: json['name'] as String?,
  docs: (json['docs'] as List<dynamic>?)?.map((e) => e as String).toList(),
  notes: json['notes'] as String?,
);

Map<String, dynamic> _$FacilityVerificationUpdateToJson(
  FacilityVerificationUpdate instance,
) => <String, dynamic>{
  'userId': instance.userId,
  'name': instance.name,
  'docs': instance.docs,
  'notes': instance.notes,
};

FacilityVerification _$FacilityVerificationFromJson(
  Map<String, dynamic> json,
) => FacilityVerification(
  userId: json['userId'] as String,
  facilityId: json['facilityId'] as String,
  villageId: json['villageId'] as String,
  name: json['name'] as String,
  docs:
      (json['docs'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  status: (json['status'] as num).toInt(),
  verificationId: json['verificationId'] as String,
  verifiedAt: DateTime.parse(json['verifiedAt'] as String),
  verifiedBy: DateTime.parse(json['verifiedBy'] as String),
  insertedBy: DateTime.parse(json['insertedBy'] as String),
  insertedAt: DateTime.parse(json['insertedAt'] as String),
  statusHistory: (json['statusHistory'] as List<dynamic>)
      .map((e) => StatusHistory.fromJson(e as Map<String, dynamic>))
      .toList(),
  notes: json['notes'] as String,
);

Map<String, dynamic> _$FacilityVerificationToJson(
  FacilityVerification instance,
) => <String, dynamic>{
  'userId': instance.userId,
  'facilityId': instance.facilityId,
  'villageId': instance.villageId,
  'name': instance.name,
  'docs': instance.docs,
  'notes': instance.notes,
  'status': instance.status,
  'verificationId': instance.verificationId,
  'verifiedAt': instance.verifiedAt.toIso8601String(),
  'verifiedBy': instance.verifiedBy.toIso8601String(),
  'insertedBy': instance.insertedBy.toIso8601String(),
  'insertedAt': instance.insertedAt.toIso8601String(),
  'statusHistory': instance.statusHistory,
};
