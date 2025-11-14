// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'materials.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Material _$MaterialFromJson(Map<String, dynamic> json) => Material(
  name: json['name'] as String,
  desc: json['desc'] as String?,
  materialId: json['materialId'] as String,
);

Map<String, dynamic> _$MaterialToJson(Material instance) => <String, dynamic>{
  'name': instance.name,
  'desc': instance.desc,
  'materialId': instance.materialId,
};

MaterialVerificationPayload _$MaterialVerificationPayloadFromJson(
  Map<String, dynamic> json,
) => MaterialVerificationPayload(
  type: json['type'] as String,
  name: json['name'] as String,
  userId: json['userId'] as String,
  materialId: json['materialId'] as String,
  villageId: json['villageId'] as String,
  qty: json['qty'] as String,
  unit: json['unit'] as String,
  docs:
      (json['docs'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  notes: json['notes'] as String,
);

Map<String, dynamic> _$MaterialVerificationPayloadToJson(
  MaterialVerificationPayload instance,
) => <String, dynamic>{
  'type': instance.type,
  'name': instance.name,
  'userId': instance.userId,
  'materialId': instance.materialId,
  'villageId': instance.villageId,
  'qty': instance.qty,
  'unit': instance.unit,
  'docs': instance.docs,
  'notes': instance.notes,
};

MaterialVerificationUpdate _$MaterialVerificationUpdateFromJson(
  Map<String, dynamic> json,
) => MaterialVerificationUpdate(
  userId: json['userId'] as String,
  name: json['name'] as String,
  materialId: json['materialId'] as String,
  villageId: json['villageId'] as String,
  type: json['type'] as String,
  qty: json['qty'] as String?,
  unit: json['unit'] as String?,
  docs: (json['docs'] as List<dynamic>?)?.map((e) => e as String).toList(),
  notes: json['notes'] as String?,
);

Map<String, dynamic> _$MaterialVerificationUpdateToJson(
  MaterialVerificationUpdate instance,
) => <String, dynamic>{
  'type': instance.type,
  'name': instance.name,
  'userId': instance.userId,
  'materialId': instance.materialId,
  'villageId': instance.villageId,
  'qty': instance.qty,
  'unit': instance.unit,
  'docs': instance.docs,
  'notes': instance.notes,
};

MaterialVerification _$MaterialVerificationFromJson(
  Map<String, dynamic> json,
) => MaterialVerification(
  type: json['type'] as String,
  qty: json['qty'] as String,
  unit: json['unit'] as String,
  materialId: json['materialId'] as String,
  villageId: json['villageId'] as String,
  name: json['name'] as String,
  docs:
      (json['docs'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
  status: (json['status'] as num).toInt(),
  verificationId: json['verificationId'] as String,
  verifiedAt: DateTime.parse(json['verifiedAt'] as String),
  verifiedBy: json['verifiedBy'] as String,
  insertedBy: json['insertedBy'] as String,
  insertedAt: DateTime.parse(json['insertedAt'] as String),
  statusHistory:
      (json['statusHistory'] as List<dynamic>?)
          ?.map((e) => StatusHistory.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
  notes: json['notes'] as String,
);

Map<String, dynamic> _$MaterialVerificationToJson(
  MaterialVerification instance,
) => <String, dynamic>{
  'type': instance.type,
  'materialId': instance.materialId,
  'villageId': instance.villageId,
  'qty': instance.qty,
  'unit': instance.unit,
  'notes': instance.notes,
  'name': instance.name,
  'docs': instance.docs,
  'status': instance.status,
  'verificationId': instance.verificationId,
  'verifiedAt': instance.verifiedAt.toIso8601String(),
  'verifiedBy': instance.verifiedBy,
  'insertedBy': instance.insertedBy,
  'insertedAt': instance.insertedAt.toIso8601String(),
  'statusHistory': instance.statusHistory,
};

MaterialVerificationVerification _$MaterialVerificationVerificationFromJson(
  Map<String, dynamic> json,
) => MaterialVerificationVerification(
  userId: json['userId'] as String,
  materialId: json['materialId'] as String,
  updateId: json['updateId'] as String,
  status: (json['status'] as num).toInt(),
  comments: json['comments'] as String?,
);

Map<String, dynamic> _$MaterialVerificationVerificationToJson(
  MaterialVerificationVerification instance,
) => <String, dynamic>{
  'userId': instance.userId,
  'materialId': instance.materialId,
  'updateId': instance.updateId,
  'status': instance.status,
  'comments': instance.comments,
};
