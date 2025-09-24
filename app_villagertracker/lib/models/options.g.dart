// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'options.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OptionStage _$OptionStageFromJson(Map<String, dynamic> json) => OptionStage(
  stageId: json['stageId'] as String,
  name: json['name'] as String,
  desc: json['desc'] as String?,
  position: (json['position'] as num?)?.toInt(),
  deleted: json['deleted'] as bool,
);

Map<String, dynamic> _$OptionStageToJson(OptionStage instance) =>
    <String, dynamic>{
      'stageId': instance.stageId,
      'name': instance.name,
      'desc': ?instance.desc,
      'position': ?instance.position,
      'deleted': instance.deleted,
    };

Option _$OptionFromJson(Map<String, dynamic> json) => Option(
  optionId: json['optionId'] as String,
  name: json['name'] as String,
  desc: json['desc'] as String?,
  deleted: json['deleted'] as bool,
  stages: (json['stages'] as List<dynamic>)
      .map((e) => OptionStage.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$OptionToJson(Option instance) => <String, dynamic>{
  'optionId': instance.optionId,
  'name': instance.name,
  'desc': ?instance.desc,
  'deleted': instance.deleted,
  'stages': instance.stages,
};
