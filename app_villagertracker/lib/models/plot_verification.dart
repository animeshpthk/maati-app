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

  PlotVerification({
    required this.currentStage,
    required this.docs,
    required this.insertedBy,
    required this.name,
    required this.notes,
    required this.status,
    required this.statusHistory,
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
