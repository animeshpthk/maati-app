import 'package:json_annotation/json_annotation.dart';

part 'feedback.g.dart';

enum FeedbackType { feedback, complaint }

extension FeedbackTypeExtension on FeedbackType {
  String get displayName {
    switch (this) {
      case FeedbackType.feedback:
        return 'Feedback';
      case FeedbackType.complaint:
        return 'Complaint';
    }
  }

  String get outputName {
    switch (this) {
      case FeedbackType.feedback:
        return 'feedback';
      case FeedbackType.complaint:
        return 'complaint';
    }
  }

  static FeedbackType fromOutputName(String name) {
    switch (name) {
      case 'feedback':
        return FeedbackType.feedback;
      case 'complaint':
        return FeedbackType.complaint;
      default:
        throw ArgumentError('Invalid feedbackType output name: $name');
    }
  }
}

FeedbackType feedbackTypeFromJson(String str) =>
    FeedbackTypeExtension.fromOutputName(str);
String feedbackTypeToJson(FeedbackType feedbackType) => feedbackType.outputName;

enum Type { plot, family, village, others }

extension TypeExtension on Type {
  String get displayName {
    switch (this) {
      case Type.plot:
        return 'Plot';
      case Type.family:
        return 'Family';
      case Type.village:
        return 'Village';
      case Type.others:
        return 'Others';
    }
  }

  String get outputName {
    switch (this) {
      case Type.plot:
        return 'plot';
      case Type.family:
        return 'family';
      case Type.village:
        return 'village';
      case Type.others:
        return 'others';
    }
  }

  static Type fromOutputName(String name) {
    switch (name) {
      case 'plot':
        return Type.plot;
      case 'family':
        return Type.family;
      case 'village':
        return Type.village;
      case 'others':
        return Type.others;
      default:
        throw ArgumentError('Invalid type output name: $name');
    }
  }
}

Type typeFromJson(String str) => TypeExtension.fromOutputName(str);
String typeToJson(Type type) => type.outputName;

@JsonSerializable()
class FeedbackPayload {
  @JsonKey(fromJson: feedbackTypeFromJson, toJson: feedbackTypeToJson)
  final FeedbackType feedbackType;
  @JsonKey(fromJson: typeFromJson, toJson: typeToJson)
  final Type type;
  final String name;
  final String mobile;
  final String email;
  final String villageId;
  final String? familyId;
  final String? plotId;
  final String comments;
  final List<String> docs;

  FeedbackPayload({
    required this.feedbackType,
    required this.type,
    required this.name,
    required this.mobile,
    required this.email,
    required this.villageId,
    this.familyId,
    this.plotId,
    required this.comments,
    required this.docs,
  });

  factory FeedbackPayload.fromJson(Map<String, dynamic> json) =>
      _$FeedbackPayloadFromJson(json);

  Map<String, dynamic> toJson() => _$FeedbackPayloadToJson(this);
}

@JsonSerializable()
class FeedbackAction {
  final String userId;
  final int status;
  final String comments;
  final String verifier;
  FeedbackAction({
    required this.userId,
    required this.status,
    required this.comments,
    this.verifier = "",
  });
  factory FeedbackAction.fromJson(Map<String, dynamic> json) =>
      _$FeedbackActionFromJson(json);
  Map<String, dynamic> toJson() => _$FeedbackActionToJson(this);
}

@JsonSerializable()
class FeedbackShort {
  final String feedbackId;
  final FeedbackType feedbackType;
  final Type type;
  final String name;
  final String mobile;
  final String email;
  final String villageId;
  final String? plotId;
  final String? familyId;
  final String comments;
  final List<String> docs;
  final DateTime insertedAt;
  final DateTime updatedAt;
  FeedbackShort({
    required this.feedbackId,
    required this.feedbackType,
    required this.type,
    required this.name,
    required this.mobile,
    required this.email,
    required this.villageId,
    this.plotId,
    this.familyId,
    required this.comments,
    required this.docs,
    required this.insertedAt,
    required this.updatedAt,
  });
  factory FeedbackShort.fromJson(Map<String, dynamic> json) =>
      _$FeedbackShortFromJson(json);
  Map<String, dynamic> toJson() => _$FeedbackShortToJson(this);
}

@JsonSerializable()
class FeedbackWrapper {
  final Feedback feedback;
  FeedbackWrapper({required this.feedback});
  factory FeedbackWrapper.fromJson(Map<String, dynamic> json) =>
      _$FeedbackWrapperFromJson(json);
  Map<String, dynamic> toJson() => _$FeedbackWrapperToJson(this);
}

@JsonSerializable()
class Feedback {
  final String feedbackId;
  final FeedbackType feedbackType;
  final Type type;
  final String name;
  final String mobile;
  final String email;
  final String villageId;
  final String? plotId;
  final String? familyId;
  final String comments;
  final List<String> docs;
  final int? currentStatus;
  final DateTime insertedAt;
  final DateTime updatedAt;
  final List<FeedbackStatusHistory> statusHistory;
  Feedback({
    required this.feedbackId,
    required this.feedbackType,
    required this.type,
    required this.name,
    required this.mobile,
    required this.email,
    required this.villageId,
    this.plotId,
    this.familyId,
    required this.comments,
    required this.docs,
    this.currentStatus,
    required this.insertedAt,
    required this.updatedAt,
    required this.statusHistory,
  });
  factory Feedback.fromJson(Map<String, dynamic> json) =>
      _$FeedbackFromJson(json);
  Map<String, dynamic> toJson() => _$FeedbackToJson(this);
}

@JsonSerializable()
class FeedbackStatusHistory {
  final int status;
  final String comments;
  final String verifier;
  final DateTime time;
  FeedbackStatusHistory({
    required this.status,
    required this.comments,
    required this.verifier,
    required this.time,
  });
  factory FeedbackStatusHistory.fromJson(Map<String, dynamic> json) =>
      _$FeedbackStatusHistoryFromJson(json);
  Map<String, dynamic> toJson() => _$FeedbackStatusHistoryToJson(this);
}
