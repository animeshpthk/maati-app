// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'building.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Stage _$StageFromJson(Map<String, dynamic> json) => Stage(
  stageId: json['stageId'] as String,
  deleted: json['deleted'] as bool,
  name: json['name'] as String,
  desc: json['desc'] as String?,
);

Map<String, dynamic> _$StageToJson(Stage instance) => <String, dynamic>{
  'stageId': instance.stageId,
  'deleted': instance.deleted,
  'name': instance.name,
  'desc': instance.desc,
};

Building _$BuildingFromJson(Map<String, dynamic> json) => Building(
  typeId: json['typeId'] as String,
  name: json['name'] as String,
  villageId: json['villageId'] as String,
  deleted: json['deleted'] as bool,
  stages: (json['stages'] as List<dynamic>)
      .map((e) => Stage.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$BuildingToJson(Building instance) => <String, dynamic>{
  'typeId': instance.typeId,
  'name': instance.name,
  'villageId': instance.villageId,
  'deleted': instance.deleted,
  'stages': instance.stages,
};

Plot _$PlotFromJson(Map<String, dynamic> json) => Plot(
  typeId: json['typeId'] as String,
  name: json['name'] as String,
  villageId: json['villageId'] as String,
  deleted: json['deleted'] as bool,
  stagesCompleted: (json['stagesCompleted'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  plotId: json['plotId'] as String,
  familyId: json['familyId'] as String?,
  docs:
      (json['docs'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
);

Map<String, dynamic> _$PlotToJson(Plot instance) => <String, dynamic>{
  'typeId': instance.typeId,
  'name': instance.name,
  'villageId': instance.villageId,
  'familyId': ?instance.familyId,
  'deleted': instance.deleted,
  'stagesCompleted': instance.stagesCompleted,
  'plotId': instance.plotId,
  'docs': instance.docs,
};

PlotPayload _$PlotPayloadFromJson(Map<String, dynamic> json) => PlotPayload(
  name: json['name'] as String,
  typeId: json['typeId'] as String,
  villageId: json['villageId'] as String,
  familyId: json['familyId'] as String?,
  deleted: json['deleted'] as bool?,
  docs: (json['docs'] as List<dynamic>?)?.map((e) => e as String).toList(),
);

Map<String, dynamic> _$PlotPayloadToJson(PlotPayload instance) =>
    <String, dynamic>{
      'name': instance.name,
      'typeId': instance.typeId,
      'villageId': instance.villageId,
      'familyId': ?instance.familyId,
      'deleted': ?instance.deleted,
      'docs': instance.docs,
    };
