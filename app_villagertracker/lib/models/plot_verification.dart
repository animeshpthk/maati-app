import 'package:json_annotation/json_annotation.dart';

part 'plot_verification.g.dart';

@JsonSerializable()
class PlotVerification {
  // Required for both create and update
  final String currentStage;
  final List<String> docs;
  final String insertedBy;
  final String name;
  final String notes;
  final int status;
  final List<PlotVerificationStatusHistory> statusHistory;
  final String verificationId;
  final DateTime verifiedAt;
  final String verifiedBy;

  PlotVerification({
    required this.currentStage,
    required this.docs,
    required this.insertedBy,
    required this.name,
    required this.notes,
    required this.status,
    required this.statusHistory,
    required this.verificationId,
    required this.verifiedAt,
    required this.verifiedBy,
  });

  factory PlotVerification.fromJson(Map<String, dynamic> json) =>
      _$PlotVerificationFromJson(json);

  Map<String, dynamic> toJson() => _$PlotVerificationToJson(this);
}

@JsonSerializable()
class PlotVerificationStatusHistory {
  final String comments;
  final int status;
  final DateTime time;
  final String verifier;
  PlotVerificationStatusHistory({
    required this.comments,
    required this.status,
    required this.time,
    required this.verifier,
  });
  factory PlotVerificationStatusHistory.fromJson(Map<String, dynamic> json) =>
      _$PlotVerificationStatusHistoryFromJson(json);
  Map<String, dynamic> toJson() => _$PlotVerificationStatusHistoryToJson(this);
}

@JsonSerializable(includeIfNull: false)
class PlotVerificationPayload {
  final String userId;
  final String? currentStage;
  final String? name;
  final List<String> docs;
  final String? notes;
  PlotVerificationPayload({
    required this.userId,
    this.currentStage,
    this.name,
    required this.docs,
    this.notes,
  });
  factory PlotVerificationPayload.fromJson(Map<String, dynamic> json) =>
      _$PlotVerificationPayloadFromJson(json);
  Map<String, dynamic> toJson() => _$PlotVerificationPayloadToJson(this);
}

@JsonSerializable()
class PlotVerificationVerification {
  final String userId;
  final int status;
  final String comments;
  PlotVerificationVerification({
    required this.userId,
    required this.status,
    required this.comments,
  });
  factory PlotVerificationVerification.fromJson(Map<String, dynamic> json) =>
      _$PlotVerificationVerificationFromJson(json);
  Map<String, dynamic> toJson() => _$PlotVerificationVerificationToJson(this);
}

@JsonSerializable()
class PlotVerificationDelete {
  final String userId;
  final String comments;
  PlotVerificationDelete({required this.userId, required this.comments});
  factory PlotVerificationDelete.fromJson(Map<String, dynamic> json) =>
      _$PlotVerificationDeleteFromJson(json);
  Map<String, dynamic> toJson() => _$PlotVerificationDeleteToJson(this);
}
