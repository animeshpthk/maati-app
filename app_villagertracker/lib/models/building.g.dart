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
  items: (json['items'] as List<dynamic>)
      .map((e) => Stage.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$BuildingToJson(Building instance) => <String, dynamic>{
  'typeId': instance.typeId,
  'name': instance.name,
  'villageId': instance.villageId,
  'deleted': instance.deleted,
  'items': instance.items,
};
