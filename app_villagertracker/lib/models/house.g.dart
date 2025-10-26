// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'house.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

House _$HouseFromJson(Map<String, dynamic> json) => House(
  mukhiyaName: json['mukhiyaName'] as String,
  typeId: json['typeId'] as String,
  villageId: json['villageId'] as String,
  familyId: json['familyId'] as String,
  numberOfHome: (json['numberOfHome'] as num?)?.toInt() ?? 1,
  homeDetails: (json['homeDetails'] as List<dynamic>)
      .map((e) => HomeDetail.fromJson(e as Map<String, dynamic>))
      .toList(),
  plotId: json['plotId'] as String,
  deleted: json['deleted'] as bool,
);

Map<String, dynamic> _$HouseToJson(House instance) => <String, dynamic>{
  'mukhiyaName': instance.mukhiyaName,
  'typeId': instance.typeId,
  'villageId': instance.villageId,
  'familyId': instance.familyId,
  'numberOfHome': instance.numberOfHome,
  'homeDetails': instance.homeDetails,
  'plotId': instance.plotId,
  'deleted': instance.deleted,
};

HousePayload _$HousePayloadFromJson(Map<String, dynamic> json) => HousePayload(
  mukhiyaName: json['mukhiyaName'] as String,
  typeId: json['typeId'] as String,
  villageId: json['villageId'] as String,
  familyId: json['familyId'] as String,
  numberOfHome: (json['numberOfHome'] as num?)?.toInt() ?? 1,
  homeDetails: (json['homeDetails'] as List<dynamic>)
      .map((e) => HomeDetail.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$HousePayloadToJson(HousePayload instance) =>
    <String, dynamic>{
      'mukhiyaName': instance.mukhiyaName,
      'typeId': instance.typeId,
      'villageId': instance.villageId,
      'familyId': instance.familyId,
      'numberOfHome': instance.numberOfHome,
      'homeDetails': instance.homeDetails,
    };

HouseUpdate _$HouseUpdateFromJson(Map<String, dynamic> json) => HouseUpdate(
  mukhiyaName: json['mukhiyaName'] as String?,
  villageId: json['villageId'] as String,
  familyId: json['familyId'] as String?,
  numberOfHome: (json['numberOfHome'] as num?)?.toInt() ?? 1,
  homeDetails: (json['homeDetails'] as List<dynamic>?)
      ?.map((e) => HomeDetail.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$HouseUpdateToJson(HouseUpdate instance) =>
    <String, dynamic>{
      'mukhiyaName': instance.mukhiyaName,
      'villageId': instance.villageId,
      'familyId': instance.familyId,
      'numberOfHome': instance.numberOfHome,
      'homeDetails': instance.homeDetails,
    };

HomeDetail _$HomeDetailFromJson(Map<String, dynamic> json) => HomeDetail(
  familyId: json['familyId'] as String,
  mukhiyaName: json['mukhiyaName'] as String,
  docs:
      (json['docs'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  homeId: json['homeId'] as String? ?? "",
  currentStage: json['currentStage'] as String? ?? "",
  stagesCompleted:
      (json['stagesCompleted'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
);

Map<String, dynamic> _$HomeDetailToJson(HomeDetail instance) =>
    <String, dynamic>{
      'mukhiyaName': instance.mukhiyaName,
      'familyId': instance.familyId,
      'docs': instance.docs,
      'homeId': instance.homeId,
      'currentStage': instance.currentStage,
      'stagesCompleted': instance.stagesCompleted,
    };
