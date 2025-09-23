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
  final String familyId;
  final bool deleted;
  final List<String> docs;
  final List<Stage> stagesCompleted;

  Plot({
    required this.typeId,
    required this.name,
    required this.villageId,
    required this.deleted,
    required this.docs,
    required this.stagesCompleted,
    required this.familyId,
  });

  factory Plot.fromJson(Map<String, dynamic> json) => _$PlotFromJson(json);
  Map<String, dynamic> toJson() => _$PlotToJson(this);
}
