import 'package:json_annotation/json_annotation.dart';
part 'house.g.dart';

@JsonSerializable()
class House {
  String mukhiyaName;
  String typeId;
  String villageId;
  String familyId;
  int numberOfHome;
  List<HomeDetail> homeDetails;
  String plotId;
  bool deleted;

  House({
    required this.mukhiyaName,
    required this.typeId,
    required this.villageId,
    required this.familyId,
    this.numberOfHome = 1,
    required this.homeDetails,
    required this.plotId,
    required this.deleted,
  });

  factory House.fromJson(Map<String, dynamic> json) => _$HouseFromJson(json);

  Map<String, dynamic> toJson() => _$HouseToJson(this);
}

@JsonSerializable()
class HousePayload {
  String mukhiyaName;
  String typeId;
  String villageId;
  String familyId;
  int numberOfHome;
  List<HomeDetail> homeDetails;

  HousePayload({
    required this.mukhiyaName,
    required this.typeId,
    required this.villageId,
    required this.familyId,
    this.numberOfHome = 1,
    required this.homeDetails,
  });

  factory HousePayload.fromJson(Map<String, dynamic> json) =>
      _$HousePayloadFromJson(json);

  Map<String, dynamic> toJson() => _$HousePayloadToJson(this);
}

@JsonSerializable()
class HouseUpdate {
  String? mukhiyaName;
  String villageId;
  String? familyId;
  int numberOfHome;
  List<HomeDetail>? homeDetails;

  HouseUpdate({
    required this.mukhiyaName,
    required this.villageId,
    required this.familyId,
    this.numberOfHome = 1,
    required this.homeDetails,
  });

  factory HouseUpdate.fromJson(Map<String, dynamic> json) =>
      _$HouseUpdateFromJson(json);

  Map<String, dynamic> toJson() => _$HouseUpdateToJson(this);
}

@JsonSerializable()
class HomeDetail {
  String mukhiyaName;
  String familyId;
  List<String> docs;
  String homeId;
  String currentStage;
  List<String> stagesCompleted;

  HomeDetail({
    required this.familyId,
    required this.mukhiyaName,
    this.docs = const [],
    this.homeId = "",
    this.currentStage = "",
    this.stagesCompleted = const [],
  });

  factory HomeDetail.fromJson(Map<String, dynamic> json) =>
      _$HomeDetailFromJson(json);

  Map<String, dynamic> toJson() => _$HomeDetailToJson(this);
  // Converter
  static String _toString(dynamic value) => value?.toString() ?? '';
  static dynamic _fromString(String value) => value;
}
