import 'package:json_annotation/json_annotation.dart';
part 'meeting.g.dart';

class DateTimeConverter implements JsonConverter<DateTime, String> {
  const DateTimeConverter();

  @override
  DateTime fromJson(String json) => DateTime.parse(json);

  @override
  String toJson(DateTime object) {
    // This removes the seconds, milliseconds, and time zone from the string.
    return object.toIso8601String().substring(0, 16);
  }
}

@JsonSerializable()
class Meeting {
  @JsonKey(includeIfNull: false)
  final String? meetingId;

  final String villageId;
  final String venue;
  @DateTimeConverter()
  final DateTime time;
  final String heldBy;
  @JsonKey(includeIfNull: false)
  final List<String>? photos;
  @JsonKey(includeIfNull: false)
  final List<String>? docs;
  final List<String> attendees;
  @JsonKey(includeIfNull: false)
  final String? notes;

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
  Meeting.create({
    required this.villageId,
    required this.attendees,
    required this.venue,
    required this.time,
    required this.heldBy,
    this.photos,
    this.docs,
    this.notes,
  }) : meetingId = null;

  factory Meeting.fromJson(Map<String, dynamic> json) =>
      _$MeetingFromJson(json);

  Map<String, dynamic> toJson() => _$MeetingToJson(this);
}

@JsonSerializable()
class MeetingUpdate {
  final String heldBy;
  @JsonKey(includeIfNull: false)
  final String? venue;
  @DateTimeConverter()
  @JsonKey(includeIfNull: false)
  final DateTime? time;
  @JsonKey(includeIfNull: false)
  final List<String>? photos;
  @JsonKey(includeIfNull: false)
  final List<String>? docs;
  @JsonKey(includeIfNull: false)
  final List<String>? attendees;
  @JsonKey(includeIfNull: false)
  final String? notes;

  MeetingUpdate({
    required this.heldBy,
    this.attendees,
    this.venue,
    this.time,
    this.photos,
    this.docs,
    this.notes,
  });

  factory MeetingUpdate.fromJson(Map<String, dynamic> json) =>
      _$MeetingUpdateFromJson(json);

  Map<String, dynamic> toJson() => _$MeetingUpdateToJson(this);
}

@JsonSerializable()
class MeetingUpdateResponse {
  @JsonKey(includeIfNull: false)
  final String? venue;
  @DateTimeConverter()
  @JsonKey(includeIfNull: false)
  final DateTime? time;
  @JsonKey(includeIfNull: false)
  final List<String>? photos;
  @JsonKey(includeIfNull: false)
  final List<String>? docs;
  @JsonKey(includeIfNull: false)
  final List<String>? attendees;
  @JsonKey(includeIfNull: false)
  final String? notes;

  MeetingUpdateResponse({
    this.attendees,
    this.venue,
    this.time,
    this.photos,
    this.docs,
    this.notes,
  });

  factory MeetingUpdateResponse.fromJson(Map<String, dynamic> json) =>
      _$MeetingUpdateResponseFromJson(json);

  Map<String, dynamic> toJson() => _$MeetingUpdateResponseToJson(this);
}
