// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'family.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FamilySmall _$FamilySmallFromJson(Map<String, dynamic> json) => FamilySmall(
  familyId: json['familyId'] as String,
  mukhiyaName: json['mukhiyaName'] as String,
  mukhiyaPhoto: json['mukhiyaPhoto'] as String,
  relocationOption: FamilySmall._toString(json['relocationOption']),
);

Map<String, dynamic> _$FamilySmallToJson(FamilySmall instance) =>
    <String, dynamic>{
      'familyId': instance.familyId,
      'mukhiyaName': instance.mukhiyaName,
      'mukhiyaPhoto': instance.mukhiyaPhoto,
      'relocationOption': FamilySmall._fromString(instance.relocationOption),
    };

Family _$FamilyFromJson(Map<String, dynamic> json) => Family(
  familyId: json['familyId'] as String,
  villageId: json['villageId'] as String,
  lat: (json['lat'] as num).toDouble(),
  long: (json['long'] as num).toDouble(),
  mukhiyaName: json['mukhiyaName'] as String,
  mukhiyaPhoto: json['mukhiyaPhoto'] as String,
  mukhiyaAge: json['mukhiyaAge'] as String,
  mukhiyaHealth: json['mukhiyaHealth'] as String,
  relocationOption: Family._toString(json['relocationOption']),
  currentOptionStage: (json['currentOptionStage'] as num).toInt(),
  currentOptionSubStage: (json['currentOptionSubStage'] as num).toInt(),
  members: (json['members'] as List<dynamic>)
      .map((e) => Member.fromJson(e as Map<String, dynamic>))
      .toList(),
  plots: (json['plots'] as List<dynamic>).map((e) => e as String).toList(),
  docs: (json['docs'] as List<dynamic>).map((e) => e as String).toList(),
  photos: (json['photos'] as List<dynamic>).map((e) => e as String).toList(),
  updates: (json['updates'] as List<dynamic>)
      .map((e) => e as Map<String, dynamic>)
      .toList(),
);

Map<String, dynamic> _$FamilyToJson(Family instance) => <String, dynamic>{
  'familyId': instance.familyId,
  'villageId': instance.villageId,
  'lat': instance.lat,
  'long': instance.long,
  'mukhiyaName': instance.mukhiyaName,
  'mukhiyaPhoto': instance.mukhiyaPhoto,
  'mukhiyaAge': instance.mukhiyaAge,
  'mukhiyaHealth': instance.mukhiyaHealth,
  'relocationOption': Family._fromString(instance.relocationOption),
  'currentOptionStage': instance.currentOptionStage,
  'currentOptionSubStage': instance.currentOptionSubStage,
  'members': instance.members,
  'plots': instance.plots,
  'docs': instance.docs,
  'photos': instance.photos,
  'updates': instance.updates,
};

Member _$MemberFromJson(Map<String, dynamic> json) => Member(
  name: json['name'] as String,
  age: json['age'] as String,
  gender: json['gender'] as String,
  healthStatus: json['healthStatus'] as String,
  photo: json['photo'] as String,
  currentOptionStage: (json['currentOptionStage'] as num).toInt(),
  currentOptionSubStage: (json['currentOptionSubStage'] as num).toInt(),
  relocationOption: json['relocationOption'] as String,
  updates: (json['updates'] as List<dynamic>)
      .map((e) => e as Map<String, dynamic>)
      .toList(),
);

Map<String, dynamic> _$MemberToJson(Member instance) => <String, dynamic>{
  'name': instance.name,
  'age': instance.age,
  'gender': instance.gender,
  'healthStatus': instance.healthStatus,
  'photo': instance.photo,
  'currentOptionStage': instance.currentOptionStage,
  'currentOptionSubStage': instance.currentOptionSubStage,
  'relocationOption': instance.relocationOption,
  'updates': instance.updates,
};
