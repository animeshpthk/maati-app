import 'package:app_villagertracker/models/status_history.dart';
import 'package:json_annotation/json_annotation.dart';
part 'facilities.g.dart';

@JsonSerializable()
class Facility {
  final String name;
  final String villageId;
  final String facilityId;
  final bool deleted;

  Facility({
    required this.name,
    required this.villageId,
    required this.facilityId,
    required this.deleted,
  });

  factory Facility.fromJson(Map<String, dynamic> json) =>
      _$FacilityFromJson(json);

  Map<String, dynamic> toJson() => _$FacilityToJson(this);
}

@JsonSerializable()
class FacilityVerificationPayload {
  final String userId;
  final String facilityId;
  final String villageId;
  final String name;
  final List<String> docs;
  final String notes;

  FacilityVerificationPayload({
    required this.userId,
    required this.facilityId,
    required this.villageId,
    required this.name,
    this.docs = const [],
    required this.notes,
  });

  factory FacilityVerificationPayload.fromJson(Map<String, dynamic> json) =>
      _$FacilityVerificationPayloadFromJson(json);

  Map<String, dynamic> toJson() => _$FacilityVerificationPayloadToJson(this);
}

@JsonSerializable()
class FacilityVerificationUpdate {
  final String userId;
  final String? name;
  final List<String>? docs;
  final String? notes;

  FacilityVerificationUpdate({
    required this.userId,
    this.name,
    this.docs,
    this.notes,
  });

  factory FacilityVerificationUpdate.fromJson(Map<String, dynamic> json) =>
      _$FacilityVerificationUpdateFromJson(json);

  Map<String, dynamic> toJson() => _$FacilityVerificationUpdateToJson(this);
}

@JsonSerializable()
class FacilityVerification {
  final String facilityId;
  final String villageId;
  final String name;
  @JsonKey(defaultValue: [])
  final List<String> docs;
  final String notes;
  final int status;
  final String verificationId;
  final DateTime verifiedAt;
  final String verifiedBy;
  final String insertedBy;
  final DateTime insertedAt;
  @JsonKey(defaultValue: [])
  final List<StatusHistory> statusHistory;

  FacilityVerification({
    required this.facilityId,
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

  factory FacilityVerification.fromJson(Map<String, dynamic> json) =>
      _$FacilityVerificationFromJson(json);

  Map<String, dynamic> toJson() => _$FacilityVerificationToJson(this);
}

@JsonSerializable()
class FacilityVerificationVerification {
  final String userId;
  final String facilityId;
  final String verificationId;
  final int status;
  final String? comments;

  FacilityVerificationVerification({
    required this.userId,
    required this.facilityId,
    required this.verificationId,
    required this.status,
    this.comments,
  });

  factory FacilityVerificationVerification.fromJson(
    Map<String, dynamic> json,
  ) => _$FacilityVerificationVerificationFromJson(json);

  Map<String, dynamic> toJson() =>
      _$FacilityVerificationVerificationToJson(this);
}
