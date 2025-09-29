// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plot_verification.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlotVerification _$PlotVerificationFromJson(Map<String, dynamic> json) =>
    PlotVerification(
      currentStage: json['currentStage'] as String,
      docs: (json['docs'] as List<dynamic>).map((e) => e as String).toList(),
      insertedBy: json['insertedBy'] as String,
      name: json['name'] as String,
      notes: json['notes'] as String,
      status: (json['status'] as num).toInt(),
      statusHistory: (json['statusHistory'] as List<dynamic>)
          .map(
            (e) => PlotVerificationStatusHistory.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    );

Map<String, dynamic> _$PlotVerificationToJson(PlotVerification instance) =>
    <String, dynamic>{
      'currentStage': instance.currentStage,
      'docs': instance.docs,
      'insertedBy': instance.insertedBy,
      'name': instance.name,
      'notes': instance.notes,
      'status': instance.status,
      'statusHistory': instance.statusHistory,
    };

PlotVerificationStatusHistory _$PlotVerificationStatusHistoryFromJson(
  Map<String, dynamic> json,
) => PlotVerificationStatusHistory(
  comments: json['comments'] as String,
  status: (json['status'] as num).toInt(),
  time: DateTime.parse(json['time'] as String),
  verifier: json['verifier'] as String,
);

Map<String, dynamic> _$PlotVerificationStatusHistoryToJson(
  PlotVerificationStatusHistory instance,
) => <String, dynamic>{
  'comments': instance.comments,
  'status': instance.status,
  'time': instance.time.toIso8601String(),
  'verifier': instance.verifier,
};
