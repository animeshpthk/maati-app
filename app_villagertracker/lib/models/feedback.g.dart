// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feedback.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FeedbackPayload _$FeedbackPayloadFromJson(Map<String, dynamic> json) =>
    FeedbackPayload(
      feedbackType: feedbackTypeFromJson(json['feedbackType'] as String),
      type: typeFromJson(json['type'] as String),
      name: json['name'] as String,
      mobile: json['mobile'] as String,
      email: json['email'] as String,
      villageId: json['villageId'] as String,
      familyId: json['familyId'] as String?,
      plotId: json['plotId'] as String?,
      comments: json['comments'] as String,
      docs: (json['docs'] as List<dynamic>).map((e) => e as String).toList(),
    );

Map<String, dynamic> _$FeedbackPayloadToJson(FeedbackPayload instance) =>
    <String, dynamic>{
      'feedbackType': feedbackTypeToJson(instance.feedbackType),
      'type': typeToJson(instance.type),
      'name': instance.name,
      'mobile': instance.mobile,
      'email': instance.email,
      'villageId': instance.villageId,
      'familyId': instance.familyId,
      'plotId': instance.plotId,
      'comments': instance.comments,
      'docs': instance.docs,
    };

FeedbackAction _$FeedbackActionFromJson(Map<String, dynamic> json) =>
    FeedbackAction(
      userId: json['userId'] as String,
      status: (json['status'] as num).toInt(),
      comments: json['comments'] as String,
      verifier: json['verifier'] as String? ?? "",
    );

Map<String, dynamic> _$FeedbackActionToJson(FeedbackAction instance) =>
    <String, dynamic>{
      'userId': instance.userId,
      'status': instance.status,
      'comments': instance.comments,
      'verifier': instance.verifier,
    };

FeedbackShort _$FeedbackShortFromJson(Map<String, dynamic> json) =>
    FeedbackShort(
      feedbackId: json['feedbackId'] as String,
      feedbackType: $enumDecode(_$FeedbackTypeEnumMap, json['feedbackType']),
      type: $enumDecode(_$TypeEnumMap, json['type']),
      name: json['name'] as String,
      mobile: json['mobile'] as String,
      email: json['email'] as String,
      villageId: json['villageId'] as String,
      plotId: json['plotId'] as String?,
      familyId: json['familyId'] as String?,
      comments: json['comments'] as String,
      docs: (json['docs'] as List<dynamic>).map((e) => e as String).toList(),
      insertedAt: DateTime.parse(json['insertedAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$FeedbackShortToJson(FeedbackShort instance) =>
    <String, dynamic>{
      'feedbackId': instance.feedbackId,
      'feedbackType': _$FeedbackTypeEnumMap[instance.feedbackType]!,
      'type': _$TypeEnumMap[instance.type]!,
      'name': instance.name,
      'mobile': instance.mobile,
      'email': instance.email,
      'villageId': instance.villageId,
      'plotId': instance.plotId,
      'familyId': instance.familyId,
      'comments': instance.comments,
      'docs': instance.docs,
      'insertedAt': instance.insertedAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

const _$FeedbackTypeEnumMap = {
  FeedbackType.feedback: 'feedback',
  FeedbackType.complaint: 'complaint',
};

const _$TypeEnumMap = {
  Type.plot: 'plot',
  Type.family: 'family',
  Type.village: 'village',
  Type.others: 'others',
};

FeedbackWrapper _$FeedbackWrapperFromJson(Map<String, dynamic> json) =>
    FeedbackWrapper(
      feedback: Feedback.fromJson(json['feedback'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$FeedbackWrapperToJson(FeedbackWrapper instance) =>
    <String, dynamic>{'feedback': instance.feedback};

Feedback _$FeedbackFromJson(Map<String, dynamic> json) => Feedback(
  feedbackId: json['feedbackId'] as String,
  feedbackType: $enumDecode(_$FeedbackTypeEnumMap, json['feedbackType']),
  type: $enumDecode(_$TypeEnumMap, json['type']),
  name: json['name'] as String,
  mobile: json['mobile'] as String,
  email: json['email'] as String,
  villageId: json['villageId'] as String,
  plotId: json['plotId'] as String?,
  familyId: json['familyId'] as String?,
  comments: json['comments'] as String,
  docs: (json['docs'] as List<dynamic>).map((e) => e as String).toList(),
  currentStatus: (json['currentStatus'] as num?)?.toInt(),
  insertedAt: DateTime.parse(json['insertedAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
  statusHistory: (json['statusHistory'] as List<dynamic>)
      .map((e) => FeedbackStatusHistory.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$FeedbackToJson(Feedback instance) => <String, dynamic>{
  'feedbackId': instance.feedbackId,
  'feedbackType': _$FeedbackTypeEnumMap[instance.feedbackType]!,
  'type': _$TypeEnumMap[instance.type]!,
  'name': instance.name,
  'mobile': instance.mobile,
  'email': instance.email,
  'villageId': instance.villageId,
  'plotId': instance.plotId,
  'familyId': instance.familyId,
  'comments': instance.comments,
  'docs': instance.docs,
  'currentStatus': instance.currentStatus,
  'insertedAt': instance.insertedAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
  'statusHistory': instance.statusHistory,
};

FeedbackStatusHistory _$FeedbackStatusHistoryFromJson(
  Map<String, dynamic> json,
) => FeedbackStatusHistory(
  status: (json['status'] as num).toInt(),
  comments: json['comments'] as String,
  verifier: json['verifier'] as String,
  time: DateTime.parse(json['time'] as String),
);

Map<String, dynamic> _$FeedbackStatusHistoryToJson(
  FeedbackStatusHistory instance,
) => <String, dynamic>{
  'status': instance.status,
  'comments': instance.comments,
  'verifier': instance.verifier,
  'time': instance.time.toIso8601String(),
};
