import 'package:json_annotation/json_annotation.dart';
part 'user.g.dart';

@JsonSerializable()
class User {
  String sub;
  String email;
  String name;
  String role;
  String mobile;

  User({
    required this.sub,
    required this.email,
    required this.name,
    required this.role,
    required this.mobile,
  });

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);

  Map<String, dynamic> toJson() => _$UserToJson(this);
}
