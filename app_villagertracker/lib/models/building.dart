import 'package:json_annotation/json_annotation.dart';
part 'building.g.dart';

@JsonSerializable()
class Stage {
  final String stageId;
  final bool deleted;
  final String name;
  final String? desc;

  Stage({
    required this.stageId,
    required this.deleted,
    required this.name,
    this.desc,
  });
  factory Stage.fromJson(Map<String, dynamic> json) => _$StageFromJson(json);

  Map<String, dynamic> toJson() => _$StageToJson(this);
}

@JsonSerializable()
class Building {
  final String typeId;
  final String name;
  final String villageId;
  final bool deleted;
  final List<Stage> stages;

  Building({
    required this.typeId,
    required this.name,
    required this.villageId,
    required this.deleted,
    required this.stages,
  });

  factory Building.fromJson(Map<String, dynamic> json) =>
      _$BuildingFromJson(json);
  Map<String, dynamic> toJson() => _$BuildingToJson(this);
}

@JsonSerializable()
class Plot {
  final String typeId;
  final String name;
  final String villageId;
  @JsonKey(includeIfNull: false)
  final String? familyId;
  final bool deleted;
  final List<String> stagesCompleted;
  final String plotId;
  // @JsonKey(defaultValue: const [])
  // final List<String> docs;

  Plot({
    required this.typeId,
    required this.name,
    required this.villageId,
    required this.deleted,
    required this.stagesCompleted,
    required this.plotId,
    this.familyId,
    // this.docs = const [],
  });

  factory Plot.fromJson(Map<String, dynamic> json) => _$PlotFromJson(json);
  Map<String, dynamic> toJson() => _$PlotToJson(this);
}

@JsonSerializable()
class PlotPayload {
  // Required for both create and update
  final String name;
  final String typeId; // validated by backend
  final String villageId; // validated by backend

  // Optional
  @JsonKey(includeIfNull: false)
  final String? familyId;
  @JsonKey(includeIfNull: false)
  final bool? deleted;

  @JsonKey(includeFromJson: false, includeToJson: false)
  final bool isEdit;
  // final List<String>? docs;

  PlotPayload({
    required this.name,
    required this.typeId,
    required this.villageId,
    this.familyId,
    this.deleted,
    this.isEdit = false,
    // this.docs,
  });

  factory PlotPayload.fromJson(Map<String, dynamic> json) =>
      _$PlotPayloadFromJson(json);

  Map<String, dynamic> toJson() {
    final json = _$PlotPayloadToJson(this);
    if (!isEdit) {
      // json["docs"] = null;
    }
    return json;
  }
}
