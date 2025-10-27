// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'status_history.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StatusHistory _$StatusHistoryFromJson(Map<String, dynamic> json) =>
    StatusHistory(
      comments: json['comments'] as String,
      status: (json['status'] as num).toInt(),
      time: DateTime.parse(json['time'] as String),
      verifier: json['verifier'] as String,
    );

Map<String, dynamic> _$StatusHistoryToJson(StatusHistory instance) =>
    <String, dynamic>{
      'comments': instance.comments,
      'status': instance.status,
      'time': instance.time.toIso8601String(),
      'verifier': instance.verifier,
    };
