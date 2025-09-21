import 'package:json_annotation/json_annotation.dart';
part 'meeting.g.dart';

@JsonSerializable()
class Meeting {
  String meetingId;
  String villageId;
  String venue;
  DateTime time;
  String heldBy;
  List<String> photos;
  List<String> docs;
  String notes;

  Meeting({
    required this.meetingId,
    required this.villageId,
    required this.venue,
    required this.time,
    required this.heldBy,
    required this.photos,
    required this.docs,
    required this.notes,
  });

  factory Meeting.fromJson(Map<String, dynamic> json) =>
      _$MeetingFromJson(json);

  Map<String, dynamic> toJson() => _$MeetingToJson(this);
}
