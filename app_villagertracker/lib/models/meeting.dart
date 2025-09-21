import 'package:json_annotation/json_annotation.dart';
part 'meeting.g.dart';

@JsonSerializable()
class Meeting {
  String meetingId;
  String villageId;
  String venue;
  DateTime time;
  String heldBy;
  List<String>? photos;
  List<String>? docs;
  List<String> attendees;
  String? notes;

  Meeting({
    required this.meetingId,
    required this.villageId,
    required this.attendees,
    required this.venue,
    required this.time,
    required this.heldBy,
    this.photos,
    this.docs,
    this.notes,
  });

  factory Meeting.fromJson(Map<String, dynamic> json) =>
      _$MeetingFromJson(json);

  Map<String, dynamic> toJson() => _$MeetingToJson(this);
}
