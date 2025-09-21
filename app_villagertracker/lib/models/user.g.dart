// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

User _$UserFromJson(Map<String, dynamic> json) => User(
  sub: json['sub'] as String,
  email: json['email'] as String,
  name: json['name'] as String,
  role: json['role'] as String,
  mobile: json['mobile'] as String,
);

Map<String, dynamic> _$UserToJson(User instance) => <String, dynamic>{
  'sub': instance.sub,
  'email': instance.email,
  'name': instance.name,
  'role': instance.role,
  'mobile': instance.mobile,
};
