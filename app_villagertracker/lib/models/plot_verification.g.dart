// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plot_verification.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlotVerification _$PlotVerificationFromJson(Map<String, dynamic> json) =>
    PlotVerification(
      type: json['type'] as String? ?? 'plot',
      currentStage: json['currentStage'] as String,
      docs:
          (json['docs'] as List<dynamic>?)?.map((e) => e as String).toList() ??
          const [],
      insertedBy: json['insertedBy'] as String,
      insertedAt: json['insertedAt'] as String,
      name: json['name'] as String,
      notes: json['notes'] as String,
      status: (json['status'] as num).toInt(),
      statusHistory:
          (json['statusHistory'] as List<dynamic>?)
              ?.map((e) => StatusHistory.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      verificationId: json['verificationId'] as String,
      verifiedAt: DateTime.parse(json['verifiedAt'] as String),
      verifiedBy: json['verifiedBy'] as String,
      homeId: json['homeId'] as String?,
    );

Map<String, dynamic> _$PlotVerificationToJson(PlotVerification instance) =>
    <String, dynamic>{
      'type': instance.type,
      'currentStage': instance.currentStage,
      'docs': instance.docs,
      'insertedBy': instance.insertedBy,
      'insertedAt': instance.insertedAt,
      'name': instance.name,
      'notes': instance.notes,
      'status': instance.status,
      'statusHistory': instance.statusHistory,
      'verificationId': instance.verificationId,
      'verifiedAt': instance.verifiedAt.toIso8601String(),
      'verifiedBy': instance.verifiedBy,
      'homeId': instance.homeId,
    };

PlotVerificationPayload _$PlotVerificationPayloadFromJson(
  Map<String, dynamic> json,
) => PlotVerificationPayload(
  userId: json['userId'] as String,
  currentStage: json['currentStage'] as String?,
  name: json['name'] as String?,
  docs: (json['docs'] as List<dynamic>).map((e) => e as String).toList(),
  notes: json['notes'] as String?,
  type: json['type'] as String? ?? "plot",
);

Map<String, dynamic> _$PlotVerificationPayloadToJson(
  PlotVerificationPayload instance,
) => <String, dynamic>{
  'userId': instance.userId,
  'type': instance.type,
  'currentStage': ?instance.currentStage,
  'name': ?instance.name,
  'docs': instance.docs,
  'notes': ?instance.notes,
};

PlotVerificationVerification _$PlotVerificationVerificationFromJson(
  Map<String, dynamic> json,
) => PlotVerificationVerification(
  plotId: json['plotId'] as String,
  verificationId: json['verificationId'] as String,
  userId: json['userId'] as String,
  status: (json['status'] as num).toInt(),
  comments: json['comments'] as String,
);

Map<String, dynamic> _$PlotVerificationVerificationToJson(
  PlotVerificationVerification instance,
) => <String, dynamic>{
  'plotId': instance.plotId,
  'verificationId': instance.verificationId,
  'userId': instance.userId,
  'status': instance.status,
  'comments': instance.comments,
};

PlotVerificationDelete _$PlotVerificationDeleteFromJson(
  Map<String, dynamic> json,
) => PlotVerificationDelete(
  userId: json['userId'] as String,
  comments: json['comments'] as String,
);

Map<String, dynamic> _$PlotVerificationDeleteToJson(
  PlotVerificationDelete instance,
) => <String, dynamic>{
  'userId': instance.userId,
  'comments': instance.comments,
};
