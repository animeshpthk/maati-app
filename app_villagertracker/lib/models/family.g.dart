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
  lat: _toDouble(json['lat']),
  long: _toDouble(json['long']),
  mukhiyaName: json['mukhiyaName'] as String,
  mukhiyaPhoto: json['mukhiyaPhoto'] as String,
  mukhiyaAge: json['mukhiyaAge'] as String,
  mukhiyaHealth: json['mukhiyaHealth'] as String,
  relocationOption: Family._toString(json['relocationOption']),
  currentStage: json['currentStage'] as String,
  currentOptionStage: _toInt(json['currentOptionStage']),
  currentOptionSubStage: _toInt(json['currentOptionSubStage']),
  members: (json['members'] as List<dynamic>)
      .map((e) => Member.fromJson(e as Map<String, dynamic>))
      .toList(),
  plots: (json['plots'] as List<dynamic>).map((e) => e as String).toList(),
  docs: (json['docs'] as List<dynamic>).map((e) => e as String).toList(),
  photos: (json['photos'] as List<dynamic>).map((e) => e as String).toList(),
  stagesCompleted: (json['stagesCompleted'] as List<dynamic>)
      .map((e) => e as String)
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
  'currentStage': instance.currentStage,
  'currentOptionStage': instance.currentOptionStage,
  'currentOptionSubStage': instance.currentOptionSubStage,
  'members': instance.members,
  'plots': instance.plots,
  'docs': instance.docs,
  'photos': instance.photos,
  'stagesCompleted': instance.stagesCompleted,
};

Member _$MemberFromJson(Map<String, dynamic> json) => Member(
  name: json['name'] as String,
  age: json['age'] as String,
  gender: json['gender'] as String,
  healthStatus: json['healthStatus'] as String,
  photo: json['photo'] as String,
  currentStage: json['currentStage'] as String,
  currentOptionStage: _toInt(json['currentOptionStage']),
  currentOptionSubStage: _toInt(json['currentOptionSubStage']),
  relocationOption: json['relocationOption'] as String,
  stagesCompleted: (json['stagesCompleted'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
);

Map<String, dynamic> _$MemberToJson(Member instance) => <String, dynamic>{
  'name': instance.name,
  'age': instance.age,
  'gender': instance.gender,
  'healthStatus': instance.healthStatus,
  'photo': instance.photo,
  'currentStage': instance.currentStage,
  'currentOptionStage': instance.currentOptionStage,
  'currentOptionSubStage': instance.currentOptionSubStage,
  'relocationOption': instance.relocationOption,
  'stagesCompleted': instance.stagesCompleted,
};

UpdateDelete _$UpdateDeleteFromJson(Map<String, dynamic> json) => UpdateDelete(
  name: json['name'] as String?,
  age: json['age'] as String?,
  gender: json['gender'] as String?,
  type: json['type'] as String,
  userId: json['userId'] as String,
  familyId: json['familyId'] as String,
  updateId: json['updateId'] as String,
);

Map<String, dynamic> _$UpdateDeleteToJson(UpdateDelete instance) =>
    <String, dynamic>{
      'type': instance.type,
      'name': ?instance.name,
      'age': ?instance.age,
      'gender': ?instance.gender,
      'userId': instance.userId,
      'familyId': instance.familyId,
      'updateId': instance.updateId,
    };

UpdateUpdate _$UpdateUpdateFromJson(Map<String, dynamic> json) => UpdateUpdate(
  name: json['name'] as String?,
  userId: json['userId'] as String,
  docs: (json['docs'] as List<dynamic>?)?.map((e) => e as String).toList(),
  notes: json['notes'] as String?,
  nameUpdate: json['nameUpdate'] as String?,
);

Map<String, dynamic> _$UpdateUpdateToJson(UpdateUpdate instance) =>
    <String, dynamic>{
      'name': ?instance.name,
      'docs': ?instance.docs,
      'userId': instance.userId,
      'notes': ?instance.notes,
      'nameUpdate': ?instance.nameUpdate,
    };
