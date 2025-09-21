// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'family.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Family _$FamilyFromJson(Map<String, dynamic> json) => Family(
  familyId: json['familyId'] as String,
  mukhiyaName: json['mukhiyaName'] as String,
  mukhiyaPhoto: json['mukhiyaPhoto'] as String,
  relocationOption: (json['relocationOption'] as num).toInt(),
);

Map<String, dynamic> _$FamilyToJson(Family instance) => <String, dynamic>{
  'familyId': instance.familyId,
  'mukhiyaName': instance.mukhiyaName,
  'mukhiyaPhoto': instance.mukhiyaPhoto,
  'relocationOption': instance.relocationOption,
};
