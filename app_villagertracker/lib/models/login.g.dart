// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'login.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LoginRequest _$LoginRequestFromJson(Map<String, dynamic> json) => LoginRequest(
  role: rankFromJson(json['role'] as String),
  mobile_number: json['mobile_number'] as String,
  password: json['password'] as String,
  emp_id: json['emp_id'] as String,
  is_app: json['is_app'] as bool? ?? true,
);

Map<String, dynamic> _$LoginRequestToJson(LoginRequest instance) =>
    <String, dynamic>{
      'role': rankToJson(instance.role),
      'mobile_number': instance.mobile_number,
      'password': instance.password,
      'emp_id': instance.emp_id,
      'is_app': instance.is_app,
    };
