import 'package:app_villagertracker/models/status_history.dart';
import 'package:json_annotation/json_annotation.dart';
part 'materials.g.dart';

@JsonSerializable()
class Material {
  final String name;
  final String? desc;
  final String materialId;

  Material({required this.name, this.desc, required this.materialId});

  factory Material.fromJson(Map<String, dynamic> json) =>
      _$MaterialFromJson(json);

  Map<String, dynamic> toJson() => _$MaterialToJson(this);
}

@JsonSerializable()
class MaterialVerificationPayload {
  final String type;
  final String name;
  final String userId;
  final String materialId;
  final String villageId;
  final String qty;
  final String unit;
  final List<String> docs;
  final String notes;

  MaterialVerificationPayload({
    required this.type,
    required this.name,
    required this.userId,
    required this.materialId,
    required this.villageId,
    required this.qty,
    required this.unit,
    this.docs = const [],
    required this.notes,
  });

  factory MaterialVerificationPayload.fromJson(Map<String, dynamic> json) =>
      _$MaterialVerificationPayloadFromJson(json);

  Map<String, dynamic> toJson() => _$MaterialVerificationPayloadToJson(this);
}

@JsonSerializable()
class MaterialVerificationUpdate {
  final String type;
  final String name;
  final String userId;
  final String materialId;
  final String villageId;
  final String? qty;
  final String? unit;
  final List<String>? docs;
  final String? notes;

  MaterialVerificationUpdate({
    required this.userId,
    required this.name,
    required this.materialId,
    required this.villageId,
    required this.type,
    this.qty,
    this.unit,
    this.docs,
    this.notes,
  });

  factory MaterialVerificationUpdate.fromJson(Map<String, dynamic> json) =>
      _$MaterialVerificationUpdateFromJson(json);

  Map<String, dynamic> toJson() => _$MaterialVerificationUpdateToJson(this);
}

@JsonSerializable()
class MaterialVerification {
  final String type;
  final String materialId;
  final String villageId;
  final String qty;
  final String unit;
  final String notes;
  final String name;
  @JsonKey(defaultValue: [])
  final List<String> docs;
  final int status;
  final String verificationId;
  final DateTime verifiedAt;
  final String verifiedBy;
  final String insertedBy;
  final DateTime insertedAt;
  @JsonKey(defaultValue: [])
  final List<StatusHistory> statusHistory;

  MaterialVerification({
    required this.type,
    required this.qty,
    required this.unit,
    required this.materialId,
    required this.villageId,
    required this.name,
    this.docs = const [],
    required this.status,
    required this.verificationId,
    required this.verifiedAt,
    required this.verifiedBy,
    required this.insertedBy,
    required this.insertedAt,
    this.statusHistory = const [],
    required this.notes,
  });

  factory MaterialVerification.fromJson(Map<String, dynamic> json) =>
      _$MaterialVerificationFromJson(json);

  Map<String, dynamic> toJson() => _$MaterialVerificationToJson(this);
}

@JsonSerializable()
class MaterialVerificationVerification {
  final String userId;
  final String materialId;
  final String updateId;
  final int status;
  final String? comments;

  MaterialVerificationVerification({
    required this.userId,
    required this.materialId,
    required this.updateId,
    required this.status,
    this.comments,
  });

  factory MaterialVerificationVerification.fromJson(
    Map<String, dynamic> json,
  ) => _$MaterialVerificationVerificationFromJson(json);

  Map<String, dynamic> toJson() =>
      _$MaterialVerificationVerificationToJson(this);
}
