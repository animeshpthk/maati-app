import 'package:json_annotation/json_annotation.dart';

part 'status_history.g.dart';

@JsonSerializable()
class StatusHistory {
  final String comments;
  final int status;
  final DateTime time;
  final String verifier;
  StatusHistory({
    required this.comments,
    required this.status,
    required this.time,
    required this.verifier,
  });
  factory StatusHistory.fromJson(Map<String, dynamic> json) =>
      _$StatusHistoryFromJson(json);
  Map<String, dynamic> toJson() => _$StatusHistoryToJson(this);
}
