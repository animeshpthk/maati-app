import 'package:app_villagertracker/models/user.dart';
import 'package:json_annotation/json_annotation.dart';
part 'login.g.dart';

@JsonSerializable()
class LoginRequest {
  @JsonKey(fromJson: rankFromJson, toJson: rankToJson)
  final Rank role;
  final String mobile_number;
  final String password;
  final String emp_id;
  final bool is_app;
  LoginRequest({
    required this.role,
    required this.mobile_number,
    required this.password,
    required this.emp_id,
    this.is_app = true,
  });

  factory LoginRequest.fromJson(Map<String, dynamic> json) =>
      _$LoginRequestFromJson(json);

  Map<String, dynamic> toJson() => _$LoginRequestToJson(this);
}
