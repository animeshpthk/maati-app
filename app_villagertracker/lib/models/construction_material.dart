// import 'dart:io';
//
// import 'package:app_villagertracker/models/feedback.dart';
// import 'package:app_villagertracker/models/status_history.dart';
// import 'package:json_annotation/json_annotation.dart';
// part 'construction_material.g.dart';
//
// @JsonSerializable()
// class ConstructionMaterial {
//   final String name;
//   final String? desc;
//   final String materialId;
//
//   ConstructionMaterial({
//     required this.name,
//     this.desc,
//     required this.materialId,
//   });
//
//   factory ConstructionMaterial.fromJson(Map<String, dynamic> json) =>
//       _$ConstructionMaterialFromJson(json);
//
//   Map<String, dynamic> toJson() => _$ConstructionMaterialToJson(this);
// }
//
// @JsonSerializable()
// class ConstructionMaterialVerificationPayload {
//   final String type;
//   final String userId;
//   final String materialId;
//   final String qty;
//   final String unit;
//   final String villageId;
//   final List<String> docs;
//   final String notes;
//
//   ConstructionMaterialVerificationPayload({
//     required this.type,
//     required this.userId,
//     required this.materialId,
//     required this.qty,
//     required this.unit,
//     required this.villageId,
//     this.docs = const [],
//     required this.notes,
//   });
//
//   factory ConstructionMaterialVerificationPayload.fromJson(
//     Map<String, dynamic> json,
//   ) => _$ConstructionMaterialVerificationPayloadFromJson(json);
//
//   Map<String, dynamic> toJson() =>
//       _$ConstructionMaterialVerificationPayloadToJson(this);
// }
//
// @JsonSerializable()
// class ConstructionMaterialVerificationUpdate {
//   final String type;
//   final String userId;
//   final String materialId;
//   final String qty;
//   final String unit;
//   final String villageId;
//   final List<String> docs;
//   final String notes;
//   final String? name;
//
//   ConstructionMaterialVerificationUpdate({
//     required this.userId,
//     this.name,
//     this.docs,
//     this.notes,
//   });
//
//   factory ConstructionMaterialVerificationUpdate.fromJson(
//     Map<String, dynamic> json,
//   ) => _$ConstructionMaterialVerificationUpdateFromJson(json);
//
//   Map<String, dynamic> toJson() =>
//       _$ConstructionMaterialVerificationUpdateToJson(this);
// }
//
// @JsonSerializable()
// class ConstructionMaterialVerification {
//   final String userId;
//   final String facilityId;
//   final String villageId;
//   final String name;
//   final List<String> docs;
//   final String notes;
//   final int status;
//   final String verificationId;
//   final DateTime verifiedAt;
//   final DateTime verifiedBy;
//   final DateTime insertedBy;
//   final DateTime insertedAt;
//   final List<StatusHistory> statusHistory;
//
//   ConstructionMaterialVerification({
//     required this.userId,
//     required this.facilityId,
//     required this.villageId,
//     required this.name,
//     this.docs = const [],
//     required this.status,
//     required this.verificationId,
//     required this.verifiedAt,
//     required this.verifiedBy,
//     required this.insertedBy,
//     required this.insertedAt,
//     required this.statusHistory,
//     required this.notes,
//   });
//
//   factory ConstructionMaterialVerification.fromJson(
//     Map<String, dynamic> json,
//   ) => _$ConstructionMaterialVerificationFromJson(json);
//
//   Map<String, dynamic> toJson() =>
//       _$ConstructionMaterialVerificationToJson(this);
// }
