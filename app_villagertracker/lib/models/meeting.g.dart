// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meeting.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Meeting _$MeetingFromJson(Map<String, dynamic> json) => Meeting(
  meetingId: json['meetingId'] as String?,
  villageId: json['villageId'] as String,
  attendees: (json['attendees'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  venue: json['venue'] as String,
  time: const DateTimeConverter().fromJson(json['time'] as String),
  heldBy: json['heldBy'] as String,
  photos: (json['photos'] as List<dynamic>?)?.map((e) => e as String).toList(),
  docs: (json['docs'] as List<dynamic>?)?.map((e) => e as String).toList(),
  notes: json['notes'] as String?,
);

Map<String, dynamic> _$MeetingToJson(Meeting instance) => <String, dynamic>{
  'meetingId': ?instance.meetingId,
  'villageId': instance.villageId,
  'venue': instance.venue,
  'time': const DateTimeConverter().toJson(instance.time),
  'heldBy': instance.heldBy,
  'photos': ?instance.photos,
  'docs': ?instance.docs,
  'attendees': instance.attendees,
  'notes': ?instance.notes,
};
