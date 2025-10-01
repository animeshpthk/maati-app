// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

User _$UserFromJson(Map<String, dynamic> json) => User(
  activated: json['activated'] as bool,
  deleted: json['deleted'] as bool,
  email: json['email'] as String,
  userId: json['userId'] as String,
  name: json['name'] as String,
  role: rankFromJson(json['role'] as String),
  verified: json['verified'] as bool,
  villageID: (json['villageID'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  mobile: json['mobile'] as String,
);

Map<String, dynamic> _$UserToJson(User instance) => <String, dynamic>{
  'activated': instance.activated,
  'deleted': instance.deleted,
  'email': instance.email,
  'mobile': instance.mobile,
  'name': instance.name,
  'role': rankToJson(instance.role),
  'userId': instance.userId,
  'verified': instance.verified,
  'villageID': instance.villageID,
};
